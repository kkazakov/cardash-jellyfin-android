package com.wasp.cardash_jellyfin

import android.Manifest
import android.app.Activity
import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.media3.common.MediaItem
import androidx.media3.common.MediaMetadata
import androidx.media3.common.Player
import androidx.media3.session.MediaController
import androidx.media3.session.SessionCommand
import androidx.media3.session.SessionToken
import com.google.common.util.concurrent.ListenableFuture
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Dart <-> MediaController bridge. The service owns playback; this class
 * only sends commands, reads the current state and requests the Android 13+
 * notification permission.
 */
class JellyfinPlaybackBridge(
    private val activity: Activity,
) : MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var controllerFuture: ListenableFuture<MediaController>? = null
    private var controller: MediaController? = null
    private val pending = ArrayDeque<(MediaController) -> Unit>()
    private var pendingPermissionResult: MethodChannel.Result? = null

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }

        val token = SessionToken(
            activity,
            ComponentName(activity, JellyfinPlaybackService::class.java),
        )
        val future = MediaController.Builder(activity, token)
            .setListener(
                object : MediaController.Listener {
                    override fun onDisconnected(controller: MediaController) {
                        this@JellyfinPlaybackBridge.controller = null
                    }
                },
            )
            .buildAsync()
        controllerFuture = future
        future.addListener(
            {
                try {
                    controller = future.get()
                    while (pending.isNotEmpty()) {
                        pending.removeFirst()(controller!!)
                    }
                } catch (_: Throwable) {
                    // The service may not be available yet; later commands queue.
                }
            },
            ContextCompat.getMainExecutor(activity),
        )
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        controllerFuture?.let { MediaController.releaseFuture(it) }
        controllerFuture = null
        controller = null
        pending.clear()
        pendingPermissionResult?.success(false)
        pendingPermissionResult = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setQueue" -> result.success(setQueue(call.arguments as? Map<*, *>))
            "play" -> {
                withController { it.play() }
                result.success(true)
            }

            "pause" -> {
                withController { it.pause() }
                result.success(true)
            }

            "next" -> {
                withController {
                    if (it.hasNextMediaItem()) it.seekToNextMediaItem()
                }
                result.success(true)
            }

            "previous" -> {
                withController {
                    if (it.hasPreviousMediaItem()) it.seekToPreviousMediaItem()
                }
                result.success(true)
            }

            "seekToIndex" -> {
                val index = call.argument<Int>("index") ?: 0
                withController {
                    if (index in 0 until it.mediaItemCount) {
                        it.seekToDefaultPosition(index)
                        it.play()
                    }
                }
                result.success(true)
            }

            "seek" -> {
                val position = call.argument<Number>("positionMs")?.toLong() ?: 0L
                withController { it.seekTo(position.coerceAtLeast(0L)) }
                result.success(true)
            }

            "stop" -> {
                withController { it.stop() }
                result.success(true)
            }

            "getState" -> result.success(state())
            "notificationPermissionGranted" -> result.success(
                notificationPermissionGranted(),
            )

            "requestNotificationPermission" -> requestNotificationPermission(result)
            else -> result.notImplemented()
        }
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_NOTIFICATIONS) return false
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingPermissionResult?.success(granted)
        pendingPermissionResult = null
        return true
    }

    private fun setQueue(args: Map<*, *>?): Boolean {
        if (args == null) return false
        val baseUrl = args["baseUrl"] as? String ?: return false
        val authorization = args["authorization"] as? String ?: return false
        val playSessionId = args["playSessionId"] as? String ?: ""
        val albumId = args["albumId"] as? String ?: ""
        val albumName = args["albumName"] as? String ?: ""
        val artistName = args["artistName"] as? String ?: ""
        val artwork = args["artwork"] as? ByteArray
        val rawItems = args["items"] as? List<*> ?: return false
        if (rawItems.isEmpty()) return false

        val items = rawItems.mapNotNull { raw ->
            val item = raw as? Map<*, *> ?: return@mapNotNull null
            val trackId = item["trackId"] as? String ?: return@mapNotNull null
            val url = item["url"] as? String ?: return@mapNotNull null
            val extras = Bundle().apply {
                putString("trackId", trackId)
                putString(
                    "mediaSourceId",
                    item["mediaSourceId"] as? String ?: trackId,
                )
                putString("albumId", albumId)
                putString("albumName", albumName)
                putString("artistName", artistName)
                putInt(
                    "playlistIndex",
                    (item["index"] as? Number)?.toInt() ?: 0,
                )
                putInt("playlistLength", rawItems.size)
            }
            val durationMs = (item["durationMs"] as? Number)?.toLong() ?: 0L
            val metadata = MediaMetadata.Builder()
                .setTitle(item["title"] as? String)
                .setArtist(item["artist"] as? String)
                .setAlbumTitle(item["album"] as? String)
                .setDurationMs(durationMs)
                .setExtras(extras)
                .apply {
                    if (artwork != null && artwork.isNotEmpty()) {
                        setArtworkData(
                            artwork,
                            MediaMetadata.PICTURE_TYPE_FRONT_COVER,
                        )
                    }
                }
                .build()
            MediaItem.Builder()
                .setMediaId(trackId)
                .setUri(url)
                .setMediaMetadata(metadata)
                .build()
        }
        if (items.isEmpty()) return false

        val contextArgs = Bundle().apply {
            putString("baseUrl", baseUrl)
            putString("authorization", authorization)
            putString("playSessionId", playSessionId)
            putString("userId", args["userId"] as? String ?: "")
            putString("deviceId", args["deviceId"] as? String ?: "")
        }
        withController { controller ->
            controller.sendCustomCommand(
                SessionCommand(ACTION_SET_CONTEXT, Bundle.EMPTY),
                contextArgs,
            )
            controller.setMediaItems(items)
            controller.prepare()
            controller.play()
        }
        return true
    }

    private fun state(): Map<String, Any?> {
        val controller = controller ?: return mapOf("available" to false)
        val item = controller.currentMediaItem ?: return mapOf("available" to false)
        val metadata = item.mediaMetadata
        val extras = metadata.extras
        // Jellyfin's progressive/transcoded audio often has no duration in
        // ExoPlayer. Keep the queued track duration as the ring denominator.
        val fallbackDuration = (metadata.durationMs ?: 0L).coerceAtLeast(0L)
        val duration = if (controller.duration > 0) {
            controller.duration
        } else {
            fallbackDuration
        }
        return mapOf(
            "available" to true,
            "playing" to controller.isPlaying,
            "buffering" to (controller.playbackState == Player.STATE_BUFFERING),
            "itemId" to item.mediaId,
            "albumId" to extras?.getString("albumId"),
            "title" to metadata.title?.toString(),
            "artist" to metadata.artist?.toString(),
            "album" to metadata.albumTitle?.toString(),
            "durationMs" to duration,
            "positionMs" to controller.currentPosition.coerceAtLeast(0L),
            "index" to controller.currentMediaItemIndex,
            "hasPrevious" to controller.hasPreviousMediaItem(),
            "hasNext" to controller.hasNextMediaItem(),
            "error" to controller.playerError?.message,
        )
    }

    private fun withController(action: (MediaController) -> Unit) {
        val controller = controller
        if (controller != null) {
            action(controller)
            return
        }
        pending.addLast(action)
    }

    private fun notificationPermissionGranted(): Boolean {
        if (Build.VERSION.SDK_INT < 33) return true
        return ContextCompat.checkSelfPermission(
            activity,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (notificationPermissionGranted()) {
            result.success(true)
            return
        }
        pendingPermissionResult?.success(false)
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQUEST_NOTIFICATIONS,
        )
    }

    private companion object {
        const val CHANNEL = "com.wasp.cardash_jellyfin/jellyfin_playback"
        const val ACTION_SET_CONTEXT = "SET_CONTEXT"
        const val REQUEST_NOTIFICATIONS = 4712
    }
}
