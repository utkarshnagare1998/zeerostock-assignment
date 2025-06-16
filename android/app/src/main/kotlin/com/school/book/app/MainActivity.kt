// MainActivity.kt - Updated with proper service management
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
    
    // Background location channel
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
        
        // Background Location Channel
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
                    
                    android.util.Log.d("MainActivity", "Starting service with: clientId=$clientId, tripId=$tripId, baseUrl=$baseUrl, authToken exists=${!authToken.isNullOrEmpty()}")
                    
                    val success = startBackgroundLocationServiceWithTripData(clientId, tripId, baseUrl, authToken)
                    result.success(success)
                }
                "updateTripData" -> {
                    val arguments = call.arguments as? Map<String, String>
                    val clientId = arguments?.get("clientId")
                    val tripId = arguments?.get("tripId")
                    val baseUrl = arguments?.get("baseUrl")
                    val authToken = arguments?.get("authToken")
                    
                    updateTripDataInService(clientId, tripId, baseUrl, authToken)
                    result.success(true)
                }
                "clearTripData" -> {
                    clearTripDataInService()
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

    private fun startBackgroundLocationServiceWithTripData(
        clientId: String?, 
        tripId: String?, 
        baseUrl: String?, 
        authToken: String?
    ): Boolean {
        return try {
            // Validate required parameters
            if (clientId.isNullOrEmpty() || tripId.isNullOrEmpty()) {
                android.util.Log.e("MainActivity", "Invalid trip data: clientId=$clientId, tripId=$tripId")
                return false
            }
            
            val intent = Intent(this, BackgroundLocationService::class.java).apply {
                putExtra("clientId", clientId)
                putExtra("tripId", tripId)
                if (!baseUrl.isNullOrEmpty()) {
                    putExtra("baseUrl", baseUrl)
                }
                if (!authToken.isNullOrEmpty()) {
                    putExtra("authToken", authToken)
                }
            }
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            
            android.util.Log.d("MainActivity", "Started background service with trip data successfully")
            true
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Error starting background service", e)
            false
        }
    }

    private fun updateTripDataInService(
        clientId: String?, 
        tripId: String?, 
        baseUrl: String?, 
        authToken: String?
    ) {
        try {
            val intent = Intent(this, BackgroundLocationService::class.java).apply {
                action = "UPDATE_TRIP_DATA"
                putExtra("clientId", clientId)
                putExtra("tripId", tripId)
                if (!baseUrl.isNullOrEmpty()) {
                    putExtra("baseUrl", baseUrl)
                }
                if (!authToken.isNullOrEmpty()) {
                    putExtra("authToken", authToken)
                }
            }
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            
            android.util.Log.d("MainActivity", "Updated trip data in service")
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Error updating trip data", e)
        }
    }

    private fun clearTripDataInService() {
        try {
            val intent = Intent(this, BackgroundLocationService::class.java).apply {
                action = "CLEAR_TRIP_DATA"
            }
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            
            android.util.Log.d("MainActivity", "Cleared trip data in service")
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Error clearing trip data", e)
        }
    }

    private fun stopBackgroundLocationService() {
        try {
            val intent = Intent(this, BackgroundLocationService::class.java)
            stopService(intent)
            android.util.Log.d("MainActivity", "Stopped background location service")
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Error stopping background service", e)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        when (requestCode) {
            LOCATION_PERMISSION_REQUEST_CODE -> {
                val allGranted = grantResults.all { it == PackageManager.PERMISSION_GRANTED }
                if (allGranted) {
                    android.util.Log.d("MainActivity", "All location permissions granted")
                } else {
                    android.util.Log.d("MainActivity", "Some location permissions denied")
                    // You might want to show a dialog explaining why permissions are needed
                }
            }
        }
    }
}