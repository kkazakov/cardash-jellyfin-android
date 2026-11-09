package com.wasp.cardash_jellyfin

import android.util.Log
import androidx.media3.common.MediaItem
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/** The authenticated details the reporter needs for one album queue. */
data class JellyfinPlaybackContext(
    val baseUrl: String,
    val authorization: String,
    val playSessionId: String,
    val userId: String,
    val deviceId: String,
)

/**
 * Best-effort Jellyfin playback reporting. The access token only travels in the
 * Authorization header; this class never logs the token or the full URL.
 */
class JellyfinPlaybackReporter {
    private val executor = Executors.newSingleThreadExecutor()

    @Volatile
    private var context: JellyfinPlaybackContext? = null

    fun setContext(context: JellyfinPlaybackContext) {
        this.context = context
    }

    fun clearContext() {
        context = null
    }

    fun start(item: MediaItem?, positionMs: Long) =
        post(item, positionMs, "Playing", paused = false, failed = false)

    fun progress(item: MediaItem?, positionMs: Long, paused: Boolean) =
        post(item, positionMs, "Progress", paused, failed = false)

    fun stop(item: MediaItem?, positionMs: Long, failed: Boolean) =
        post(item, positionMs, "Stopped", paused = false, failed = failed)

    private fun post(
        item: MediaItem?,
        positionMs: Long,
        phase: String,
        paused: Boolean,
        failed: Boolean,
    ) {
        val ctx = context ?: return
        if (item == null) return
        val extras = item.mediaMetadata.extras
        val body = JSONObject().apply {
            put("ItemId", item.mediaId)
            put("MediaSourceId", extras?.getString("mediaSourceId") ?: item.mediaId)
            put("PlaySessionId", ctx.playSessionId)
            put("PositionTicks", positionMs.coerceAtLeast(0L) * 10_000L)
            put("IsMuted", false)
            put("CanSeek", true)
            put("PlayMethod", "DirectPlay")
            put("PlaylistIndex", extras?.getInt("playlistIndex", 0) ?: 0)
            put("PlaylistLength", extras?.getInt("playlistLength", 1) ?: 1)
            if (phase == "Stopped") {
                put("Failed", failed)
            } else {
                put("IsPaused", paused)
            }
        }
        executor.execute { send(ctx, phase, body) }
    }

    private fun send(ctx: JellyfinPlaybackContext, phase: String, body: JSONObject) {
        val suffix = when (phase) {
            "Progress" -> "/Progress"
            "Stopped" -> "/Stopped"
            else -> ""
        }
        val base = ctx.baseUrl.trimEnd('/')
        if (base.isEmpty()) return
        var connection: HttpURLConnection? = null
        try {
            connection = (URL("$base/Sessions/Playing$suffix").openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                connectTimeout = 6_000
                readTimeout = 6_000
                doOutput = true
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Authorization", ctx.authorization)
            }
            connection.outputStream.use {
                it.write(body.toString().toByteArray(Charsets.UTF_8))
            }
            val status = connection.responseCode
            if (status >= 400) {
                Log.w(TAG, "Playback $phase returned $status")
            }
        } catch (_: Throwable) {
            // Reporting is best-effort; playback must continue.
        } finally {
            connection?.disconnect()
        }
    }

    fun shutdown() {
        context = null
        executor.shutdownNow()
    }

    private companion object {
        const val TAG = "CarDashJellyfin"
    }
}
