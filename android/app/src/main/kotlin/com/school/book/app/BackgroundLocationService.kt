// BackgroundLocationService.kt - Enhanced with API calls
package com.school.book.app

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*

class BackgroundLocationService : Service(), LocationListener {
    companion object {
        private const val CHANNEL_ID = "background_location_channel"
        private const val NOTIFICATION_ID = 1001
        private const val FLUTTER_CHANNEL = "com.yourapp.background_location"
        private const val PREFS_NAME = "trip_background_prefs"
        private var isRunning = false
        
        fun isServiceRunning(context: Context): Boolean {
            return isRunning
        }
    }

    private lateinit var locationManager: LocationManager
    private lateinit var flutterEngine: FlutterEngine
    private lateinit var methodChannel: MethodChannel
    private lateinit var sharedPrefs: SharedPreferences
    private val serviceScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    
    // Trip data for API calls
    private var clientId: String? = null
    private var tripId: String? = null
    private var baseUrl: String = "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com" // Replace with your actual base URL
    private var authToken: String? = null

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        
        Log.d("BackgroundLocationService", "Service onCreate called")
        
        // Initialize shared preferences to store trip data
        sharedPrefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        
        // Load stored trip data
        loadTripData()
        
        // Initialize location manager
        locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        
        // Create notification channel
        createNotificationChannel()
        
        // Start as foreground service
        startForeground(NOTIFICATION_ID, createNotification())
        
        // Initialize Flutter engine for background execution
        initializeFlutterEngine()
        
        Log.d("BackgroundLocationService", "Service created successfully with trip data: clientId=$clientId, tripId=$tripId")
    }

    private fun loadTripData() {
        clientId = sharedPrefs.getString("client_id", null)
        tripId = sharedPrefs.getString("trip_id", null)
        authToken = sharedPrefs.getString("authToken", null)
        Log.d("BackgroundLocationService", "Loaded trip data: clientId=$clientId, tripId=$tripId")
    }

    private fun saveTripData(clientId: String?, tripId: String?,authToken: String?) {
        sharedPrefs.edit().apply {
            putString("client_id", clientId)
            putString("trip_id", tripId)
            putString("authToken", authToken)
            apply()
        }
        
        this.clientId = clientId
        this.tripId = tripId
        this.authToken =authToken
        
        Log.d("BackgroundLocationService", "Saved trip data: clientId=$clientId, tripId=$tripId")
    }

    private fun clearTripData() {
        sharedPrefs.edit().clear().apply()
        clientId = null
        tripId = null
        Log.d("BackgroundLocationService", "Cleared trip data")
    }

    private fun initializeFlutterEngine() {
        try {
            flutterEngine = FlutterEngine(this)
            
            val flutterLoader = FlutterInjector.instance().flutterLoader()
            flutterLoader.startInitialization(this)
            flutterLoader.ensureInitializationComplete(this, null)
            
            val dartExecutor = flutterEngine.dartExecutor
            dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
            
            // Setup method channel
            methodChannel = MethodChannel(dartExecutor.binaryMessenger, FLUTTER_CHANNEL)
            
            // Listen for trip data updates from Flutter
            methodChannel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setTripData" -> {
                        val arguments = call.arguments as? Map<String, String>
                        val newClientId = arguments?.get("clientId")
                        val newTripId = arguments?.get("tripId")
                        val authToken = arguments?.get("authToken")
                        saveTripData(newClientId, newTripId,authToken)
                        result.success(true)
                    }
                    "clearTripData" -> {
                        clearTripData()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
            
            Log.d("BackgroundLocationService", "Flutter engine initialized successfully")
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error initializing Flutter engine", e)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d("BackgroundLocationService", "onStartCommand called")
        
        // Check if trip data is provided in intent
        intent?.let {
            val intentClientId = it.getStringExtra("clientId")
            val intentTripId = it.getStringExtra("tripId")
            val intentAuthtoken = it.getStringExtra("authToken")
            
            if (intentClientId != null && intentTripId != null) {
                saveTripData(intentClientId, intentTripId,intentAuthtoken)
            }
        }
        
        startLocationTracking()
        return START_STICKY
    }

    private fun startLocationTracking() {
        try {
            val isGpsEnabled = locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
            val isNetworkEnabled = locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            
            Log.d("BackgroundLocationService", "GPS enabled: $isGpsEnabled, Network enabled: $isNetworkEnabled")
            
            if (isGpsEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.GPS_PROVIDER,
                    60000L, // 1 minute
                    10f,    // 10 meters
                    this
                )
                Log.d("BackgroundLocationService", "GPS location updates requested")
            }
            
            if (isNetworkEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.NETWORK_PROVIDER,
                    60000L,
                    10f,
                    this
                )
                Log.d("BackgroundLocationService", "Network location updates requested")
            }
            
        } catch (securityException: SecurityException) {
            Log.e("BackgroundLocationService", "Location permission not granted", securityException)
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error starting location tracking", e)
        }
    }

    override fun onLocationChanged(location: Location) {
        Log.d("BackgroundLocationService", "Location changed: ${location.latitude}, ${location.longitude}")
        
        // Send location to Flutter (if app is running)
        serviceScope.launch {
            try {
                val arguments = mapOf(
                    "latitude" to location.latitude,
                    "longitude" to location.longitude,
                    "accuracy" to location.accuracy.toDouble(),
                    "timestamp" to System.currentTimeMillis()
                )
                
                if (::methodChannel.isInitialized) {
                    methodChannel.invokeMethod("onLocationUpdate", arguments)
                    Log.d("BackgroundLocationService", "Location sent to Flutter")
                }
            } catch (e: Exception) {
                Log.e("BackgroundLocationService", "Error sending location to Flutter", e)
            }
        }
        
        // Send location to server directly (background API call)
        if (!clientId.isNullOrEmpty() && !tripId.isNullOrEmpty()) {
            serviceScope.launch {
                sendLocationToServer(location.latitude, location.longitude,)
            }
        } else {
            Log.w("BackgroundLocationService", "No trip data available for API call. clientId=$clientId, tripId=$tripId")
        }
    }

    private suspend fun sendLocationToServer(lat: Double, lon: Double) {
        try {
            Log.d("BackgroundLocationService", "Sending location to server: $lat, $lon")

            val safeClientId = clientId ?: ""
            val url = URL("$baseUrl/auth/api/active/trip/client/$safeClientId")
            val connection = url.openConnection() as HttpURLConnection

            val authToken = authToken ?: ""

            connection.apply {
                requestMethod = "POST"
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Accept", "application/json")
                setRequestProperty("Client-Id", safeClientId)
                setRequestProperty("Authorization", "Bearer $authToken")
                doOutput = true
                connectTimeout = 15000
                readTimeout = 15000
            }

            val coordinates = JSONObject().apply {
                put("lat", lat)
                put("lng", lon)
            }

            val jsonPayload = JSONObject().apply {
                put("trip_id", tripId)
                put("coordinates", coordinates)
            }

            Log.d("BackgroundLocationService", "Sending payload: $jsonPayload")

            OutputStreamWriter(connection.outputStream).use { writer ->
                writer.write(jsonPayload.toString())
                writer.flush()
            }

            val responseCode = connection.responseCode
            Log.d("BackgroundLocationService", "API Response Code: $responseCode")

            if (responseCode == HttpURLConnection.HTTP_OK || responseCode == HttpURLConnection.HTTP_CREATED) {
                val response = connection.inputStream.bufferedReader().use { it.readText() }
                Log.d("BackgroundLocationService", "Location sent to server successfully. Response: $response")

                val currentTime = SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(Date())
                updateNotification("Last update: $currentTime")
            } else {
                Log.e("BackgroundLocationService", "Server returned error code: $responseCode")
                val errorStream = connection.errorStream
                if (errorStream != null) {
                    val errorResponse = errorStream.bufferedReader().use { it.readText() }
                    Log.e("BackgroundLocationService", "Server error response: $errorResponse")
                }
                retryLocationUpdate(lat, lon)
            }

            connection.disconnect()
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error sending location to server", e)
            retryLocationUpdate(lat, lon)
        }
    }
    
    private fun retryLocationUpdate(lat: Double, lon: Double) {
        // Simple retry mechanism - retry after 2 minutes
        serviceScope.launch {
            delay(120000) // 2 minutes
            Log.d("BackgroundLocationService", "Retrying location update...")
            sendLocationToServer(lat, lon)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Background Location Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Tracking location in background for trip"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(statusText: String = "Tracking your location"): Notification {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Trip in Progress")
            .setContentText(statusText)
            .setSmallIcon(android.R.drawable.ic_menu_mylocation)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
    }
    
    private fun updateNotification(statusText: String) {
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.notify(NOTIFICATION_ID, createNotification(statusText))
    }

    override fun onDestroy() {
        super.onDestroy()
        isRunning = false
        
        Log.d("BackgroundLocationService", "Service onDestroy called")
        
        try {
            locationManager.removeUpdates(this)
            Log.d("BackgroundLocationService", "Location updates stopped")
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error stopping location updates", e)
        }
        
        serviceScope.cancel()
        
        try {
            if (::methodChannel.isInitialized) {
                methodChannel.invokeMethod("onServiceStopped", null)
            }
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error notifying Flutter", e)
        }
        
        try {
            if (::flutterEngine.isInitialized) {
                flutterEngine.destroy()
            }
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error destroying Flutter engine", e)
        }
        
        Log.d("BackgroundLocationService", "Service destroyed successfully")
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onProviderEnabled(provider: String) {
        Log.d("BackgroundLocationService", "Provider enabled: $provider")
    }

    override fun onProviderDisabled(provider: String) {
        Log.d("BackgroundLocationService", "Provider disabled: $provider")
    }

    @Deprecated("Deprecated in API level 29")
    override fun onStatusChanged(provider: String?, status: Int, extras: android.os.Bundle?) {
        Log.d("BackgroundLocationService", "Provider status changed: $provider, status: $status")
    }
}