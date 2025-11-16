package com.school.book.app

import android.Manifest
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Bundle   // ✅ ADD THIS LINE
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.view.WindowCompat

class MainActivity: FlutterActivity() {
    private val MEDIA_SCANNER_CHANNEL = "media_scanner"
    private val ANDROID_VERSION_CHANNEL = "android_version"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MEDIA_SCANNER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanFile" -> {
                        val filePath = call.argument<String>("path")
                        if (filePath != null) {
                            MediaScannerConnection.scanFile(
                                this, arrayOf(filePath), null
                            ) { path, uri ->
                                runOnUiThread { result.success("File scanned: $path") }
                            }
                        } else {
                            result.error("INVALID_ARGUMENT", "File path is null", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ANDROID_VERSION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSDKInt" -> result.success(Build.VERSION.SDK_INT)
                    else -> result.notImplemented()
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        WindowCompat.setDecorFitsSystemWindows(window, false)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }

        super.onCreate(savedInstanceState)
    }
}
