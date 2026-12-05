package com.movies2.android

import android.os.Build
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var previousCutoutMode: Int? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "movies/trailer_fullscreen")
            .setMethodCallHandler { call, result ->
                if (call.method != "setImmersive") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val controller = WindowCompat.getInsetsController(window, window.decorView)
                val systemBars = WindowInsetsCompat.Type.systemBars()
                val immersive = call.arguments == true
                updateCutoutMode(immersive)
                if (immersive) {
                    controller.systemBarsBehavior =
                        WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                    controller.hide(systemBars)
                } else {
                    controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_DEFAULT
                    controller.show(systemBars)
                }
                result.success(null)
            }
    }

    private fun updateCutoutMode(immersive: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return

        val attributes = window.attributes
        if (immersive) {
            if (previousCutoutMode == null) {
                previousCutoutMode = attributes.layoutInDisplayCutoutMode
            }
            attributes.layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        } else {
            attributes.layoutInDisplayCutoutMode = previousCutoutMode ?: return
            previousCutoutMode = null
        }
        window.attributes = attributes
    }
}
