// MainActivity.kt
package com.school.book.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    // Existing channels
    private val MEDIA_SCANNER_CHANNEL = "media_scanner"
    private val ANDROID_VERSION_CHANNEL = "android_version"
    
    // New background location channel
    private val BACKGROUND_LOCATION_CHANNEL = "com.yourapp.background_location"
    private val LOCATION_PERMISSION_REQUEST_CODE = 1001

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Existing Media Scanner Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MEDIA_SCANNER_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scanFile" -> {
                    val filePath = call.argument<String>("path")
                    if (filePath != null) {
                        MediaScannerConnection.scanFile(
                            this,
                            arrayOf(filePath),
                            null
                        ) { path, uri ->
                            runOnUiThread {
                                result.success("File scanned: $path")
                            }
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "File path is null", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Existing Android Version Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ANDROID_VERSION_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getSDKInt" -> {
                    result.success(Build.VERSION.SDK_INT)
                }
                else -> result.notImplemented()
            }
        }
        
        // New Background Location Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKGROUND_LOCATION_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "initialize" -> {
                    checkAndRequestPermissions()
                    result.success(true)
                }
                "startBackgroundTracking" -> {
                    startBackgroundLocationService()
                    result.success(true)
                }
                "startBackgroundTrackingWithTripData" -> {
                    val arguments = call.arguments as? Map<String, String>
                    val clientId = arguments?.get("clientId")
                    val tripId = arguments?.get("tripId")
                    val baseUrl = arguments?.get("baseUrl")
                    val authToken = arguments?.get("authToken")
                    startBackgroundLocationServiceWithTripData(clientId, tripId, baseUrl, authToken )
                    result.success(true)
                }
                "stopBackgroundTracking" -> {
                    stopBackgroundLocationService()
                    result.success(true)
                }
                "isServiceRunning" -> {
                    val isRunning = BackgroundLocationService.isServiceRunning(this)
                    result.success(isRunning)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    // Background Location Permission Methods
    private fun checkAndRequestPermissions() {
        val permissions = mutableListOf<String>()
        
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) 
            != PackageManager.PERMISSION_GRANTED) {
            permissions.add(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) 
            != PackageManager.PERMISSION_GRANTED) {
            permissions.add(Manifest.permission.ACCESS_COARSE_LOCATION)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_BACKGROUND_LOCATION) 
                != PackageManager.PERMISSION_GRANTED) {
                permissions.add(Manifest.permission.ACCESS_BACKGROUND_LOCATION)
            }
        }

        if (permissions.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, permissions.toTypedArray(), LOCATION_PERMISSION_REQUEST_CODE)
        }
    }

    private fun startBackgroundLocationService() {
        val intent = Intent(this, BackgroundLocationService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    // Method to start service with trip data
    private fun startBackgroundLocationServiceWithTripData(clientId: String?, tripId: String?,authToken: String?) {
        val intent = Intent(this, BackgroundLocationService::class.java).apply {
            putExtra("clientId", clientId)
            putExtra("tripId", tripId)
            putExtra("authToken",authToken)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
        android.util.Log.d("MainActivity", "Started background service with trip data: clientId=$clientId, tripId=$tripId")
    }
    
    // Method to start service with trip data
    private fun startBackgroundLocationServiceWithTripData(clientId: String?, tripId: String?, baseUrl: String?,authToken: String?) {
        val intent = Intent(this, BackgroundLocationService::class.java).apply {
            putExtra("clientId", clientId)
            putExtra("tripId", tripId)  
            putExtra("baseUrl", baseUrl)
            putExtra("authToken",authToken)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopBackgroundLocationService() {
        val intent = Intent(this, BackgroundLocationService::class.java)
        stopService(intent)
    }

    // Handle permission results
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        when (requestCode) {
            LOCATION_PERMISSION_REQUEST_CODE -> {
                // Handle location permission results
                val allGranted = grantResults.all { it == PackageManager.PERMISSION_GRANTED }
                if (allGranted) {
                    // Permissions granted
                    android.util.Log.d("MainActivity", "All location permissions granted")
                } else {
                    // Some permissions denied
                    android.util.Log.d("MainActivity", "Some location permissions denied")
                }
            }
        }
    }
}