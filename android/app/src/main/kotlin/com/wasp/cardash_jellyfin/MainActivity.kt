package com.wasp.cardash_jellyfin

import android.media.AudioManager
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var systemBridge: SystemBridge? = null
    private var jellyfinPlaybackBridge: JellyfinPlaybackBridge? = null
    private var updateBridge: UpdateBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        systemBridge = SystemBridge(this).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
        jellyfinPlaybackBridge = JellyfinPlaybackBridge(this).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
        updateBridge = UpdateBridge(this).also {
            it.attach(flutterEngine.dartExecutor.binaryMessenger)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        jellyfinPlaybackBridge?.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults,
        )
    }

    /**
     * While the app is visible, the hardware volume keys should change the same
     * media stream as the on-screen control. Without this, Android falls back
     * to the ring stream when nothing is playing and the album page and the
     * keys disagree.
     */
    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (controlsVolumeKeys() &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            adjustMediaVolume(if (keyCode == KeyEvent.KEYCODE_VOLUME_UP) 1 else -1)
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: KeyEvent?): Boolean {
        if (controlsVolumeKeys() &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            return true
        }
        return super.onKeyUp(keyCode, event)
    }

    /** Fixed-volume car units handle the keys in the vehicle amplifier. */
    private fun controlsVolumeKeys(): Boolean {
        return try {
            getSystemService(AudioManager::class.java)?.isVolumeFixed != true
        } catch (_: Throwable) {
            true
        }
    }

    private fun adjustMediaVolume(direction: Int) {
        try {
            val audio = getSystemService(AudioManager::class.java)
            audio.adjustStreamVolume(
                AudioManager.STREAM_MUSIC,
                if (direction > 0) AudioManager.ADJUST_RAISE else AudioManager.ADJUST_LOWER,
                0,
            )
        } catch (_: Throwable) {
            // Never let a volume-key edge case take down the app.
        }
    }

    override fun onDestroy() {
        systemBridge?.dispose()
        jellyfinPlaybackBridge?.dispose()
        updateBridge?.dispose()
        systemBridge = null
        jellyfinPlaybackBridge = null
        updateBridge = null
        super.onDestroy()
    }
}
