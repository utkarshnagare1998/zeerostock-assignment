// AppDelegate.swift - Fixed version with proper background handling
import UIKit
import Flutter
import CoreLocation
import flutter_background_service_ios // add this


@main
@objc class AppDelegate: FlutterAppDelegate {
    private let CHANNEL = "com.yourapp.background_location"
    private var backgroundLocationManager: BackgroundLocationManager?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)

            SwiftFlutterBackgroundServicePlugin.taskIdentifier = "com.school.book.app"

        
        guard let controller = window?.rootViewController as? FlutterViewController else {
            fatalError("rootViewController is not type FlutterViewController")
        }
        
        let methodChannel = FlutterMethodChannel(name: CHANNEL, binaryMessenger: controller.binaryMessenger)
        backgroundLocationManager = BackgroundLocationManager(methodChannel: methodChannel)
        
        methodChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let strongSelf = self else {
                result(FlutterMethodNotImplemented)
                return
            }
            
            switch call.method {
            case "initialize":
                strongSelf.backgroundLocationManager?.initialize()
                result(true)
            case "startBackgroundTracking":
                strongSelf.backgroundLocationManager?.startBackgroundTracking()
                result(true)
            case "startBackgroundTrackingWithTripData":
                if let arguments = call.arguments as? [String: String] {
                    let clientId = arguments["clientId"]
                    let tripId = arguments["tripId"]
                    let baseUrl = arguments["baseUrl"]
                    let authToken = arguments["authToken"]
                    
                    let success = strongSelf.backgroundLocationManager?.startBackgroundTrackingWithTripData(
                        clientId: clientId,
                        tripId: tripId,
                        baseUrl: baseUrl,
                        authToken: authToken
                    ) ?? false
                    result(success)
                } else {
                    result(false)
                }
            case "updateTripData":
                if let arguments = call.arguments as? [String: String] {
                    let clientId = arguments["clientId"]
                    let tripId = arguments["tripId"]
                    let baseUrl = arguments["baseUrl"]
                    let authToken = arguments["authToken"]
                    
                    strongSelf.backgroundLocationManager?.updateTripData(
                        clientId: clientId,
                        tripId: tripId,
                        baseUrl: baseUrl,
                        authToken: authToken
                    )
                    result(true)
                } else {
                    result(false)
                }
            case "clearTripData":
                strongSelf.backgroundLocationManager?.clearTripData()
                result(true)
            case "stopBackgroundTracking":
                strongSelf.backgroundLocationManager?.stopBackgroundTracking()
                result(true)
            case "isServiceRunning":
                let isRunning = strongSelf.backgroundLocationManager?.getTrackingStatus() ?? false
                result(isRunning)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    // Handle app lifecycle for background location
    override func applicationDidEnterBackground(_ application: UIApplication) {
        super.applicationDidEnterBackground(application)
        backgroundLocationManager?.handleAppDidEnterBackground()
    }
    
    override func applicationWillEnterForeground(_ application: UIApplication) {
        super.applicationWillEnterForeground(application)
        backgroundLocationManager?.handleAppWillEnterForeground()
    }
}

// BackgroundLocationManager.swift - Fixed with proper background handling
import CoreLocation
import Flutter
import UIKit
import Foundation

class BackgroundLocationManager: NSObject {
    private let methodChannel: FlutterMethodChannel
    private let locationManager = CLLocationManager()
    private var isTracking = false
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var backgroundTimer: Timer?
    private var lastKnownLocation: CLLocation?
    
    // Trip data for API calls
    private var clientId: String?
    private var tripId: String?
    private var baseUrl: String = "https://dt1wp7hrm9.execute-api.ap-south-1.amazonaws.com"
    private var authToken: String?
    
    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
    
    init(methodChannel: FlutterMethodChannel) {
        self.methodChannel = methodChannel
        super.init()
        
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10
        
        // Essential for background location
        if !isSimulator {
            if #available(iOS 9.0, *) {
                locationManager.allowsBackgroundLocationUpdates = true
            }
            locationManager.pausesLocationUpdatesAutomatically = false
        }
        
        print("BackgroundLocationManager initialized. Simulator: \(isSimulator)")
    }
    
    func getTrackingStatus() -> Bool {
        return isTracking
    }
    
    func initialize() {
        requestLocationPermissions()
    }
    
    private func requestLocationPermissions() {
        let authStatus: CLAuthorizationStatus
        if #available(iOS 14.0, *) {
            authStatus = locationManager.authorizationStatus
        } else {
            authStatus = CLLocationManager.authorizationStatus()
        }
        
        switch authStatus {
        case .notDetermined:
            if isSimulator {
                locationManager.requestWhenInUseAuthorization()
            } else {
                locationManager.requestAlwaysAuthorization()
            }
        case .denied, .restricted:
            print("Location permission denied")
        case .authorizedWhenInUse:
            if !isSimulator {
                locationManager.requestAlwaysAuthorization()
            } else {
                print("When in use permission granted (Simulator)")
            }
        case .authorizedAlways:
            print("Always location permission granted")
        @unknown default:
            if isSimulator {
                locationManager.requestWhenInUseAuthorization()
            } else {
                locationManager.requestAlwaysAuthorization()
            }
        }
    }
    
    func startBackgroundTracking() -> Bool {
        guard !isTracking else { 
            print("Location tracking already started")
            return true
        }
        
        let authStatus: CLAuthorizationStatus
        if #available(iOS 14.0, *) {
            authStatus = locationManager.authorizationStatus
        } else {
            authStatus = CLLocationManager.authorizationStatus()
        }
        
        let hasPermission = isSimulator ? 
            (authStatus == .authorizedWhenInUse || authStatus == .authorizedAlways) :
            (authStatus == .authorizedAlways)
        
        guard hasPermission else {
            print("Insufficient location permissions. Required: \(isSimulator ? "When in use" : "Always")")
            return false
        }
        
        isTracking = true
        
        // Start location updates
        locationManager.startUpdatingLocation()
        
        // For background mode, also start significant location changes
        if !isSimulator && CLLocationManager.significantLocationChangeMonitoringAvailable() {
            locationManager.startMonitoringSignificantLocationChanges()
        }
        
        // Start background task immediately
        startLongRunningBackgroundTask()
        
        print("Background location tracking started successfully")
        return true
    }
    
    func startBackgroundTrackingWithTripData(
        clientId: String?,
        tripId: String?,
        baseUrl: String?,
        authToken: String?
    ) -> Bool {
        
        guard let clientId = clientId, !clientId.isEmpty,
              let tripId = tripId, !tripId.isEmpty else {
            print("Error: Missing required trip data - clientId: \(clientId ?? "nil"), tripId: \(tripId ?? "nil")")
            return false
        }
        
        // Save trip data
        self.clientId = clientId
        self.tripId = tripId
        self.baseUrl = baseUrl ?? self.baseUrl
        self.authToken = authToken
        
        print("Starting background tracking with trip data:")
        print("- Client ID: \(clientId)")
        print("- Trip ID: \(tripId)")
        print("- Base URL: \(self.baseUrl)")
        print("- Token exists: \(authToken != nil && !authToken!.isEmpty)")
        
        return startBackgroundTracking()
    }
    
    func updateTripData(
        clientId: String?,
        tripId: String?,
        baseUrl: String?,
        authToken: String?
    ) {
        self.clientId = clientId
        self.tripId = tripId
        if let baseUrl = baseUrl {
            self.baseUrl = baseUrl
        }
        self.authToken = authToken
        
        print("Trip data updated: clientId=\(clientId ?? "nil"), tripId=\(tripId ?? "nil")")
    }
    
    func clearTripData() {
        clientId = nil
        tripId = nil
        authToken = nil
        print("Trip data cleared - API calls will stop")
    }
    
    func stopBackgroundTracking() {
        guard isTracking else { 
            print("Location tracking not running")
            return
        }
        
        isTracking = false
        
        locationManager.stopUpdatingLocation()
        
        if !isSimulator && CLLocationManager.significantLocationChangeMonitoringAvailable() {
            locationManager.stopMonitoringSignificantLocationChanges()
        }
        
        stopBackgroundTask()
        clearTripData()
        
        // Notify Flutter
        DispatchQueue.main.async {
            self.methodChannel.invokeMethod("onServiceStopped", arguments: nil)
        }
        
        print("Background location tracking stopped")
    }
    
    // FIXED: Proper background task handling
    private func startLongRunningBackgroundTask() {
        guard !isSimulator else {
            // For simulator, use regular timer
            startSimulatorTimer()
            return
        }
        
        // End previous background task if exists
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
        }
        
        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
            print("Background task will expire, cleaning up...")
            self?.stopBackgroundTask()
            // Restart background task if still tracking
            if self?.isTracking == true {
                self?.startLongRunningBackgroundTask()
            }
        }
        
        guard backgroundTask != .invalid else {
            print("Failed to start background task")
            return
        }
        
        print("Background task started with ID: \(backgroundTask)")
        
        // Start timer for periodic API calls in background
        startBackgroundTimer()
    }
    
    private func startBackgroundTimer() {
        stopBackgroundTimer()
        
        backgroundTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            print("Background timer fired - checking location and API call")
            
            // Request fresh location
            if self.isSimulator {
                // In simulator, use last known location
                if let location = self.lastKnownLocation {
                    self.handleLocationUpdate(location)
                }
            } else {
                // On device, request fresh location
                self.locationManager.requestLocation()
            }
            
            // Also make API call with last known location if available
            if let location = self.lastKnownLocation,
               let clientId = self.clientId, !clientId.isEmpty,
               let tripId = self.tripId, !tripId.isEmpty {
                self.sendLocationToServer(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude
                )
            } else {
                print("Background timer: No location or trip data available")
            }
        }
        
        // Ensure timer runs in background
        if let timer = backgroundTimer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    private func startSimulatorTimer() {
        backgroundTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            print("Simulator timer fired")
            
            if let location = self.lastKnownLocation,
               let clientId = self.clientId, !clientId.isEmpty,
               let tripId = self.tripId, !tripId.isEmpty {
                self.sendLocationToServer(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude
                )
            }
        }
    }
    
    private func stopBackgroundTimer() {
        backgroundTimer?.invalidate()
        backgroundTimer = nil
    }
    
    private func stopBackgroundTask() {
        stopBackgroundTimer()
        
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
            print("Background task ended")
        }
    }
    
    private func handleLocationUpdate(_ location: CLLocation) {
        lastKnownLocation = location
        
        print("Location updated: \(location.coordinate.latitude), \(location.coordinate.longitude) [Simulator: \(isSimulator)]")
        
        // Send location to Flutter
        let arguments: [String: Any] = [
            "latitude": location.coordinate.latitude,
            "longitude": location.coordinate.longitude,
            "accuracy": location.horizontalAccuracy,
            "timestamp": location.timestamp.timeIntervalSince1970 * 1000,
            "isSimulator": isSimulator
        ]
        
        DispatchQueue.main.async {
            self.methodChannel.invokeMethod("onLocationUpdate", arguments: arguments)
        }
        
        // Send to server if trip data is available
        if let clientId = self.clientId, !clientId.isEmpty,
           let tripId = self.tripId, !tripId.isEmpty {
            sendLocationToServer(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
        }
    }
    
    private func sendLocationToServer(latitude: Double, longitude: Double) {
        guard let clientId = self.clientId, !clientId.isEmpty,
              let tripId = self.tripId, !tripId.isEmpty else {
            print("Missing trip data - skipping API call")
            return
        }
        
        print("Sending location to server: \(latitude), \(longitude)")
        
        let urlString = "\(baseUrl)/auth/api/active/trip/client/\(clientId)"
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(clientId, forHTTPHeaderField: "Client-Id")
        request.timeoutInterval = 30
        
        if let authToken = self.authToken, !authToken.isEmpty {
            request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        }
        
        let coordinates = [
            "lat": latitude,
            "lng": longitude
        ]
        
        let payload = [
            "trip_id": tripId,
            "coordinates": coordinates
        ] as [String : Any]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payload)
            request.httpBody = jsonData
            
            print("Sending payload: \(String(data: jsonData, encoding: .utf8) ?? "Invalid JSON")")
            
            // Use background session for API calls
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = 30
            config.timeoutIntervalForResource = 60
            let session = URLSession(configuration: config)
            
            let task = session.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("Error sending location to server: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    print("API Response Code: \(httpResponse.statusCode)")
                    
                    if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                        if let data = data,
                           let responseString = String(data: data, encoding: .utf8) {
                            print("Location sent successfully. Response: \(responseString)")
                        } else {
                            print("Location sent successfully")
                        }
                    } else {
                        if let data = data,
                           let errorResponse = String(data: data, encoding: .utf8) {
                            print("Server error \(httpResponse.statusCode): \(errorResponse)")
                        } else {
                            print("Server error: \(httpResponse.statusCode)")
                        }
                    }
                }
            }
            
            task.resume()
            
        } catch {
            print("Error serializing JSON: \(error.localizedDescription)")
        }
    }
    
    func handleAppDidEnterBackground() {
        print("App entered background - maintaining location tracking")
        if isTracking {
            startLongRunningBackgroundTask()
        }
    }
    
    func handleAppWillEnterForeground() {
        print("App will enter foreground")
        if isTracking && !isSimulator {
            // Restart background task for next background session
            stopBackgroundTask()
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension BackgroundLocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        handleLocationUpdate(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        print("Location authorization changed to: \(status.rawValue) [Simulator: \(isSimulator)]")
        
        switch status {
        case .authorizedAlways:
            print("Always location permission granted")
            if isTracking {
                // Restart with proper permissions
                let wasTracking = isTracking
                isTracking = false
                if wasTracking {
                    _ = startBackgroundTracking()
                }
            }
        case .authorizedWhenInUse:
            if isSimulator {
                print("When in use location permission granted (Simulator - OK)")
            } else {
                print("When in use location permission granted - requesting always")
                manager.requestAlwaysAuthorization()
            }
        case .denied, .restricted:
            print("Location permission denied")
            stopBackgroundTracking()
        case .notDetermined:
            print("Location permission not determined")
        @unknown default:
            print("Unknown location authorization status")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location manager failed with error: \(error.localizedDescription) [Simulator: \(isSimulator)]")
        
        if let clError = error as? CLError {
            switch clError.code {
            case .locationUnknown:
                print("Location service was unable to determine location")
                // Continue tracking, might get location later
            case .denied:
                print("Location services are disabled")
                stopBackgroundTracking()
            case .network:
                print("Network error occurred")
                // Continue tracking, network might recover
            default:
                print("Other location error: \(clError.localizedDescription)")
            }
        }
    }
}