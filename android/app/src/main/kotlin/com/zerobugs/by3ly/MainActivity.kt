package com.zerobugs.by3ly

import android.app.Activity
import android.os.Build
import androidx.annotation.RequiresApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private var screenshotSink: EventChannel.EventSink? = null

    // Created lazily so older Android versions never load the API 34 class.
    private var screenCaptureCallback: Any? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SCREENSHOT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    screenshotSink = events
                }

                override fun onCancel(arguments: Any?) {
                    screenshotSink = null
                }
            })
    }

    override fun onStart() {
        super.onStart()
        // Screenshot detection is only available from Android 14 (API 34).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            registerScreenshotCallback()
        }
    }

    override fun onStop() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            unregisterScreenshotCallback()
        }
        super.onStop()
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun registerScreenshotCallback() {
        val callback = (screenCaptureCallback as? Activity.ScreenCaptureCallback)
            ?: Activity.ScreenCaptureCallback { screenshotSink?.success(null) }
                .also { screenCaptureCallback = it }
        registerScreenCaptureCallback(mainExecutor, callback)
    }

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    private fun unregisterScreenshotCallback() {
        val callback = screenCaptureCallback as? Activity.ScreenCaptureCallback ?: return
        unregisterScreenCaptureCallback(callback)
    }

    private companion object {
        const val SCREENSHOT_CHANNEL = "by3ly/screenshot"
    }
}
