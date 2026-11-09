package com.wasp.cardash_jellyfin

import android.app.PendingIntent
import android.content.Intent
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes as Media3AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.datasource.HttpDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.session.DefaultMediaNotificationProvider
import androidx.media3.session.MediaSession
import androidx.media3.session.MediaSessionService
import androidx.media3.session.SessionCommand
import androidx.media3.session.SessionResult
import com.google.common.util.concurrent.Futures
import com.google.common.util.concurrent.ListenableFuture
import java.util.concurrent.atomic.AtomicReference

/**
 * Media3 playback for one Jellyfin album queue. It owns the MediaSession,
 * audio focus, the media notification and Jellyfin playback reporting. The
 * Dart layer only sends the queue and reads the current state.
 */
@OptIn(UnstableApi::class)
class JellyfinPlaybackService : MediaSessionService() {
    private lateinit var player: ExoPlayer
    private var mediaSession: MediaSession? = null
    private val authHeader = AtomicReference<String?>(null)
    private var playbackContext: JellyfinPlaybackContext? = null
    private val reporter = JellyfinPlaybackReporter()
    private val handler = Handler(Looper.getMainLooper())
    private var audioManager: AudioManager? = null
    private var focusRequest: AudioFocusRequest? = null
    private var resumeOnFocusGain = false
    private var ducked = false
    private var savedVolume = 1f
    private var currentItem: MediaItem? = null
    private var lastPositionMs = 0L

    private val progressRunnable = object : Runnable {
        override fun run() {
            if (!player.isPlaying) return
            lastPositionMs = player.currentPosition
            reporter.progress(currentItem, lastPositionMs, paused = false)
            handler.postDelayed(this, PROGRESS_INTERVAL_MS)
        }
    }

    private val playerListener = object : Player.Listener {
        override fun onMediaItemTransition(mediaItem: MediaItem?, reason: Int) {
            val previous = currentItem
            if (previous != null && previous.mediaId != mediaItem?.mediaId) {
                reporter.stop(previous, lastPositionMs, failed = false)
                lastPositionMs = 0L
            }
            currentItem = mediaItem
            if (mediaItem != null) {
                reporter.start(mediaItem, 0L)
                scheduleProgress()
            }
        }

        override fun onPositionDiscontinuity(
            oldPosition: Player.PositionInfo,
            newPosition: Player.PositionInfo,
            reason: Int,
        ) {
            if (reason == Player.DISCONTINUITY_REASON_AUTO_TRANSITION) {
                lastPositionMs = oldPosition.positionMs.coerceAtLeast(0L)
            }
        }

        override fun onIsPlayingChanged(isPlaying: Boolean) {
            if (isPlaying) {
                if (!requestFocus()) {
                    player.pause()
                    return
                }
                if (ducked) {
                    player.volume = savedVolume
                    ducked = false
                }
                reporter.start(currentItem, player.currentPosition)
                scheduleProgress()
            } else {
                handler.removeCallbacks(progressRunnable)
                reporter.progress(
                    currentItem,
                    player.currentPosition,
                    paused = true,
                )
            }
        }

        override fun onPlaybackStateChanged(playbackState: Int) {
            if (playbackState == Player.STATE_ENDED) {
                handler.removeCallbacks(progressRunnable)
                val end = if (player.duration > 0) player.duration else lastPositionMs
                reporter.stop(currentItem, end, failed = false)
                lastPositionMs = end
            }
        }

        override fun onPlayerError(error: PlaybackException) {
            handler.removeCallbacks(progressRunnable)
            reporter.stop(currentItem, player.currentPosition, failed = true)
        }
    }

    private val sessionCallback = object : MediaSession.Callback {
        override fun onConnectAsync(
            session: MediaSession,
            controller: MediaSession.ControllerInfo,
        ): ListenableFuture<MediaSession.ConnectionResult> {
            val commands = MediaSession.ConnectionResult.DEFAULT_SESSION_COMMANDS
                .buildUpon()
                .add(SessionCommand(ACTION_SET_CONTEXT, Bundle.EMPTY))
                .build()
            return Futures.immediateFuture(
                MediaSession.ConnectionResult.AcceptedResultBuilder(
                    session,
                    controller,
                ).setAvailableSessionCommands(commands).build(),
            )
        }

        override fun onCustomCommand(
            session: MediaSession,
            controller: MediaSession.ControllerInfo,
            customCommand: SessionCommand,
            args: Bundle,
        ): ListenableFuture<SessionResult> {
            if (customCommand.customAction == ACTION_SET_CONTEXT) {
                val baseUrl = args.getString("baseUrl")
                val authorization = args.getString("authorization")
                if (baseUrl.isNullOrBlank() || authorization.isNullOrBlank()) {
                    return Futures.immediateFuture(
                        SessionResult(SessionResult.RESULT_ERROR_UNKNOWN),
                    )
                }
                val context = JellyfinPlaybackContext(
                    baseUrl = baseUrl,
                    authorization = authorization,
                    playSessionId = args.getString("playSessionId") ?: "",
                    userId = args.getString("userId") ?: "",
                    deviceId = args.getString("deviceId") ?: "",
                )
                playbackContext = context
                authHeader.set(authorization)
                reporter.setContext(context)
                return Futures.immediateFuture(
                    SessionResult(SessionResult.RESULT_SUCCESS),
                )
            }
            return super.onCustomCommand(
                session,
                controller,
                customCommand,
                args,
            )
        }
    }

    override fun onCreate() {
        super.onCreate()
        audioManager = getSystemService(AudioManager::class.java)

        val dataSourceFactory = object : HttpDataSource.Factory {
            override fun createDataSource(): HttpDataSource {
                val factory = DefaultHttpDataSource.Factory()
                authHeader.get()?.let {
                    factory.setDefaultRequestProperties(
                        mapOf("Authorization" to it),
                    )
                }
                return factory.createDataSource()
            }

            override fun setDefaultRequestProperties(
                defaultRequestProperties: Map<String, String>,
            ): HttpDataSource.Factory = this
        }

        player = ExoPlayer.Builder(this)
            .setMediaSourceFactory(DefaultMediaSourceFactory(dataSourceFactory))
            .setAudioAttributes(
                Media3AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC)
                    .build(),
                false,
            )
            .setHandleAudioBecomingNoisy(true)
            .build()
        player.addListener(playerListener)

        val sessionIntent = Intent(this, MainActivity::class.java)
        val sessionActivity = PendingIntent.getActivity(
            this,
            0,
            sessionIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        mediaSession = MediaSession.Builder(this, player)
            .setSessionActivity(sessionActivity)
            .setCallback(sessionCallback)
            .build()

        val notificationProvider = DefaultMediaNotificationProvider.Builder(this)
            .setChannelId(CHANNEL_ID)
            .setChannelName(R.string.jellyfin_playback_channel)
            .build()
        notificationProvider.setSmallIcon(R.drawable.ic_jellyfin_playback)
        setMediaNotificationProvider(notificationProvider)
    }

    override fun onGetSession(
        controllerInfo: MediaSession.ControllerInfo,
    ): MediaSession? = mediaSession

    override fun onTaskRemoved(rootIntent: Intent?) {
        if (!player.isPlaying) stopSelf()
    }

    private fun requestFocus(): Boolean {
        if (focusRequest != null) return true
        val manager = audioManager ?: return true
        val attributes = android.media.AudioAttributes.Builder()
            .setUsage(android.media.AudioAttributes.USAGE_MEDIA)
            .setContentType(android.media.AudioAttributes.CONTENT_TYPE_MUSIC)
            .build()
        val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
            .setAudioAttributes(attributes)
            .setWillPauseWhenDucked(false)
            .setOnAudioFocusChangeListener { change ->
                handler.post { handleFocusChange(change) }
            }
            .build()
        val result = manager.requestAudioFocus(request)
        if (result != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) return false
        focusRequest = request
        return true
    }

    private fun abandonFocus() {
        val request = focusRequest ?: return
        audioManager?.abandonAudioFocusRequest(request)
        focusRequest = null
    }

    private fun handleFocusChange(change: Int) {
        when (change) {
            AudioManager.AUDIOFOCUS_LOSS -> {
                resumeOnFocusGain = false
                player.pause()
                abandonFocus()
            }

            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                resumeOnFocusGain = player.isPlaying
                player.pause()
            }

            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                if (player.isPlaying) {
                    savedVolume = player.volume
                    player.volume = 0.2f
                    ducked = true
                }
            }

            AudioManager.AUDIOFOCUS_GAIN -> {
                if (ducked) {
                    player.volume = savedVolume
                    ducked = false
                }
                if (resumeOnFocusGain) {
                    resumeOnFocusGain = false
                    player.play()
                }
            }
        }
    }

    private fun scheduleProgress() {
        handler.removeCallbacks(progressRunnable)
        if (player.isPlaying) {
            handler.postDelayed(progressRunnable, PROGRESS_INTERVAL_MS)
        }
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        abandonFocus()
        reporter.clearContext()
        reporter.shutdown()
        mediaSession?.release()
        mediaSession = null
        player.release()
        super.onDestroy()
    }

    private companion object {
        const val ACTION_SET_CONTEXT = "SET_CONTEXT"
        const val CHANNEL_ID = "jellyfin_playback"
        const val PROGRESS_INTERVAL_MS = 10_000L
    }
}
