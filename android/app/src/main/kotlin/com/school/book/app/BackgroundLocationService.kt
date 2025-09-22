// BackgroundLocationService.kt - Fixed version with proper location tracking and API calls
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
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.*
import org.json.JSONObject
import org.json.JSONArray
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*

class BackgroundLocationService : Service(), LocationListener {
    companion object {
        private const val CHANNEL_ID = "background_location_channel"
        private const val NOTIFICATION_ID = 1001
        private const val PREFS_NAME = "trip_background_prefs"
        private var isRunning = false
        private const val LOCATION_UPDATE_INTERVAL = 60000L // 1 minute
        private const val MIN_DISTANCE_CHANGE = 0f // Track all location changes
        
        fun isServiceRunning(context: Context): Boolean {
            return isRunning
        }
    }

    private lateinit var locationManager: LocationManager
    private lateinit var sharedPrefs: SharedPreferences
    private val serviceScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val mainHandler = Handler(Looper.getMainLooper())
    
    // Trip data for API calls
    private var clientId: String? = null
    private var tripId: String? = null
    private var baseUrl: String = "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com"
    private var authToken: String? = null
    
    // Location tracking variables
    private var lastKnownLocation: Location? = null
    private var locationUpdateTimer: Timer? = null
    private var isLocationTrackingActive = false

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        
        Log.d("BackgroundLocationService", "Service onCreate called")
        
        // Initialize shared preferences
        sharedPrefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        
        // Load stored trip data
        loadTripData()
        
        // Initialize location manager
        locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        
        // Create notification channel
        createNotificationChannel()
        
        // Start as foreground service with persistent notification
        startForeground(NOTIFICATION_ID, createNotification())
        
        Log.d("BackgroundLocationService", "Service created successfully with trip data: clientId=$clientId, tripId=$tripId")
    }

    private fun loadTripData() {
        clientId = sharedPrefs.getString("client_id", null)
        tripId = sharedPrefs.getString("trip_id", null)
        baseUrl = sharedPrefs.getString("base_url", null) ?: "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com"
        authToken = sharedPrefs.getString("authToken", null)
        Log.d("BackgroundLocationService", "Loaded trip data: clientId=$clientId, tripId=$tripId, authToken exists: ${!authToken.isNullOrEmpty()}")
    }

    private fun saveTripData(clientId: String?, tripId: String?, baseUrl: String?, authToken: String?) {
        sharedPrefs.edit().apply {
            putString("client_id", clientId)
            putString("trip_id", tripId)
            putString("base_url", baseUrl)
            putString("authToken", authToken)
            apply()
        }
        
        this.clientId = clientId
        this.tripId = tripId
        this.baseUrl = baseUrl ?: this.baseUrl
        this.authToken = authToken
        
        Log.d("BackgroundLocationService", "Saved trip data: clientId=$clientId, tripId=$tripId")
    }

    private fun clearTripData() {
        sharedPrefs.edit().clear().apply()
        clientId = null
        tripId = null
        authToken = null
        Log.d("BackgroundLocationService", "Cleared trip data - API calls will stop")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d("BackgroundLocationService", "onStartCommand called")
        
        // Handle different intent actions
        intent?.let {
            when (it.action) {
                "STOP_SERVICE" -> {
                    stopSelf()
                    return START_NOT_STICKY
                }
                "UPDATE_TRIP_DATA" -> {
                    val intentClientId = it.getStringExtra("clientId")
                    val intentTripId = it.getStringExtra("tripId")
                    val intentBaseUrl = it.getStringExtra("baseUrl")
                    val intentAuthToken = it.getStringExtra("authToken")
                    saveTripData(intentClientId, intentTripId, intentBaseUrl, intentAuthToken)
                }
                "CLEAR_TRIP_DATA" -> {
                    clearTripData()
                }
                else -> {
                    // Default handling for trip data
                    val intentClientId = it.getStringExtra("clientId")
                    val intentTripId = it.getStringExtra("tripId")
                    val intentBaseUrl = it.getStringExtra("baseUrl")
                    val intentAuthToken = it.getStringExtra("authToken")
                    
                    if (intentClientId != null && intentTripId != null) {
                        saveTripData(intentClientId, intentTripId, intentBaseUrl, intentAuthToken)
                    }
                }
            }
        }
        
        startLocationTracking()
        startPeriodicLocationUpdates()
        return START_STICKY
    }

    private fun startLocationTracking() {
        if (isLocationTrackingActive) {
            Log.d("BackgroundLocationService", "Location tracking already active")
            return
        }
        
        try {
            // Check if location services are enabled
            val isGpsEnabled = locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
            val isNetworkEnabled = locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            
            Log.d("BackgroundLocationService", "GPS enabled: $isGpsEnabled, Network enabled: $isNetworkEnabled")
            
            if (!isGpsEnabled && !isNetworkEnabled) {
                Log.e("BackgroundLocationService", "No location providers available")
                updateNotification("Location services disabled")
                return
            }
            
            // Request location updates from GPS provider
            if (isGpsEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.GPS_PROVIDER,
                    LOCATION_UPDATE_INTERVAL,
                    MIN_DISTANCE_CHANGE,
                    this
                )
                Log.d("BackgroundLocationService", "GPS location updates requested")
            }
            
            // Request location updates from Network provider as backup
            if (isNetworkEnabled) {
                locationManager.requestLocationUpdates(
                    LocationManager.NETWORK_PROVIDER,
                    LOCATION_UPDATE_INTERVAL,
                    MIN_DISTANCE_CHANGE,
                    this
                )
                Log.d("BackgroundLocationService", "Network location updates requested")
            }
            
            // Get last known location immediately
            try {
                val lastGpsLocation = if (isGpsEnabled) {
                    locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
                } else null
                
                val lastNetworkLocation = if (isNetworkEnabled) {
                    locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
                } else null
                
                val bestLastLocation = when {
                    lastGpsLocation != null -> lastGpsLocation
                    lastNetworkLocation != null -> lastNetworkLocation
                    else -> null
                }
                
                bestLastLocation?.let {
                    Log.d("BackgroundLocationService", "Using last known location: ${it.latitude}, ${it.longitude}")
                    onLocationChanged(it)
                }
            } catch (e: SecurityException) {
                Log.e("BackgroundLocationService", "Security exception getting last known location", e)
            }
            
            isLocationTrackingActive = true
            updateNotification("Location tracking active")
            
        } catch (securityException: SecurityException) {
            Log.e("BackgroundLocationService", "Location permission not granted", securityException)
            updateNotification("Location permission denied")
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error starting location tracking", e)
            updateNotification("Error starting location tracking")
        }
    }

    private fun startPeriodicLocationUpdates() {
        // Cancel existing timer
        locationUpdateTimer?.cancel()
        
        // Create new timer for periodic updates
        locationUpdateTimer = Timer().apply {
            scheduleAtFixedRate(object : TimerTask() {
                override fun run() {
                    // If we have trip data and a last known location, send it to server
                    lastKnownLocation?.let { location ->
                        if (!clientId.isNullOrEmpty() && !tripId.isNullOrEmpty()) {
                            Log.d("BackgroundLocationService", "Periodic update: sending location to server")
                            serviceScope.launch {
                                sendLocationToServer(location.latitude, location.longitude)
                            }
                        } else {
                            Log.w("BackgroundLocationService", "Periodic update: No trip data for API call")
                        }
                    } ?: run {
                        Log.w("BackgroundLocationService", "Periodic update: No location available")
                        // Try to get current location
                        requestSingleLocationUpdate()
                    }
                }
            }, 0, LOCATION_UPDATE_INTERVAL)
        }
        
        Log.d("BackgroundLocationService", "Periodic location updates started (every ${LOCATION_UPDATE_INTERVAL/1000} seconds)")
    }

    private fun requestSingleLocationUpdate() {
        try {
            val isGpsEnabled = locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
            val isNetworkEnabled = locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            
            if (isGpsEnabled) {
                locationManager.requestSingleUpdate(LocationManager.GPS_PROVIDER, this, Looper.getMainLooper())
            } else if (isNetworkEnabled) {
                locationManager.requestSingleUpdate(LocationManager.NETWORK_PROVIDER, this, Looper.getMainLooper())
            }
        } catch (e: SecurityException) {
            Log.e("BackgroundLocationService", "Error requesting single location update", e)
        }
    }

    override fun onLocationChanged(location: Location) {
        lastKnownLocation = location
        val currentTime = SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(Date())
        
        Log.d("BackgroundLocationService", "Location changed: ${location.latitude}, ${location.longitude} at $currentTime")
        
        // Update notification with location info
        updateNotification("Last location: $currentTime")
        
        // Send location to server if trip data is available
        if (!clientId.isNullOrEmpty() && !tripId.isNullOrEmpty()) {
            serviceScope.launch {
                sendLocationToServer(location.latitude, location.longitude)
            }
        } else {
            Log.w("BackgroundLocationService", "No trip data available for API call. clientId=$clientId, tripId=$tripId")
        }
    }

    private suspend fun sendLocationToServer(lat: Double, lon: Double) {
        try {
            Log.d("BackgroundLocationService", "Sending location to server: $lat, $lon")

            val safeClientId = clientId ?: ""
            val safeTripId = tripId ?: ""
            val safeAuthToken = authToken ?: ""
            val safeBaseUrl = baseUrl ?: "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com"
            
            if (safeClientId.isEmpty() || safeTripId.isEmpty()) {
                Log.w("BackgroundLocationService", "Missing trip data - skipping API call")
                return
            }

            val url = URL("$safeBaseUrl/auth/api/active/trip/client/$safeClientId/trip/$safeTripId")
            val connection = url.openConnection() as HttpURLConnection

            connection.apply {
                requestMethod = "POST"
                setRequestProperty("Content-Type", "application/json")
                setRequestProperty("Accept", "application/json")
                setRequestProperty("Client-Id", safeClientId)
                if (safeAuthToken.isNotEmpty()) {
                    setRequestProperty("Authorization", "Bearer $safeAuthToken")
                }
                doOutput = true
                connectTimeout = 15000
                readTimeout = 15000
            }

            val coordinates = JSONObject().apply {
                put("lat", lat)
                put("lng", lon)
            }

            val item = JSONObject().apply {
                put("coordinates", coordinates)
            }
            val jsonArrayPayload = JSONArray().apply {
                put(item)
            }

            Log.d("BackgroundLocationService", "Sending payload: $jsonArrayPayload")

            OutputStreamWriter(connection.outputStream).use { writer ->
                writer.write(jsonArrayPayload.toString())
                writer.flush()
            }

            val responseCode = connection.responseCode
            Log.d("BackgroundLocationService", "API Response Code: $responseCode")

            if (responseCode == HttpURLConnection.HTTP_OK || responseCode == HttpURLConnection.HTTP_CREATED) {
                val response = connection.inputStream.bufferedReader().use { it.readText() }
                Log.d("BackgroundLocationService", "Location sent to server successfully. Response: $response")

                val currentTime = SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(Date())
                mainHandler.post {
                    updateNotification("")
                }
            } else {
                val errorResponse = try {
                    connection.errorStream?.bufferedReader()?.use { it.readText() } ?: "No error details"
                } catch (e: Exception) {
                    "Error reading response: ${e.message}"
                }
                
                Log.e("BackgroundLocationService", "Server returned error code: $responseCode, Response: $errorResponse")
                
                mainHandler.post {
                    updateNotification("API error: $responseCode")
                }
            }

            connection.disconnect()
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error sending location to server", e)
            mainHandler.post {
                updateNotification("API call failed: ${e.message?.take(20) ?: "Unknown error"}")
            }
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Trip Location Tracking",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Tracking location in background for active trip"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(statusText: String = "Tracking your location..."): Notification {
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

        // // Add stop action
        // val stopIntent = Intent(this, BackgroundLocationService::class.java).apply {
        //     action = "STOP_SERVICE"
        // }
        // val stopPendingIntent = PendingIntent.getService(
        //     this,
        //     1,
        //     stopIntent,
        //     if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
        //         PendingIntent.FLAG_IMMUTABLE
        //     } else {
        //         PendingIntent.FLAG_UPDATE_CURRENT
        //     }
        // )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Trip in Progress")
            .setContentText(statusText)
            .setSmallIcon(android.R.drawable.ic_menu_mylocation)
            .setContentIntent(pendingIntent)
            // .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Stop Trip", stopPendingIntent)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Stop Trip", null)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
    }
    
    private fun updateNotification(statusText: String) {
        try {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.notify(NOTIFICATION_ID, createNotification(statusText))
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error updating notification", e)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        isRunning = false
        isLocationTrackingActive = false
        
        Log.d("BackgroundLocationService", "Service onDestroy called - stopping all tracking")
        
        // Stop periodic updates
        locationUpdateTimer?.cancel()
        locationUpdateTimer = null
        
        // Stop location updates
        try {
            locationManager.removeUpdates(this)
            Log.d("BackgroundLocationService", "Location updates stopped")
        } catch (e: Exception) {
            Log.e("BackgroundLocationService", "Error stopping location updates", e)
        }
        
        // Cancel all coroutines
        serviceScope.cancel()
        
        // Clear trip data
        clearTripData()
        
        Log.d("BackgroundLocationService", "Service destroyed successfully")
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onProviderEnabled(provider: String) {
        Log.d("BackgroundLocationService", "Provider enabled: $provider")
        if (!isLocationTrackingActive) {
            startLocationTracking()
        }
    }

    override fun onProviderDisabled(provider: String) {
        Log.d("BackgroundLocationService", "Provider disabled: $provider")
        updateNotification("Location provider disabled: $provider")
    }

    @Deprecated("Deprecated in API level 29")
    override fun onStatusChanged(provider: String?, status: Int, extras: android.os.Bundle?) {
        Log.d("BackgroundLocationService", "Provider status changed: $provider, status: $status")
    }
}