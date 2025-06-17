// AppDelegate.swift - Simulator Compatible Version
import UIKit
import Flutter
import CoreLocation

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let CHANNEL = "com.yourapp.background_location"
    private var backgroundLocationManager: BackgroundLocationManager?
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)
        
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

// BackgroundLocationManager.swift - Simulator Safe Version
import CoreLocation
import Flutter
import UIKit

class BackgroundLocationManager: NSObject {
    private let methodChannel: FlutterMethodChannel
    private let locationManager = CLLocationManager()
    private var isTracking = false
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var timer: Timer?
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
        locationManager.distanceFilter = 10 // 10 meters
        
        // Only configure background location on real device
        if !isSimulator {
            if #available(iOS 9.0, *) {
                locationManager.allowsBackgroundLocationUpdates = true
            }
            if #available(iOS 6.0, *) {
                locationManager.pausesLocationUpdatesAutomatically = false
            }
        }
        
        print("BackgroundLocationManager initialized. Simulator: \(isSimulator)")
    }
    
    // Public method to get tracking status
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
                // In simulator, request when in use permission only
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
    
    func startBackgroundTracking() {
        guard !isTracking else { 
            print("Location tracking already started")
            return 
        }
        
        let authStatus: CLAuthorizationStatus
        if #available(iOS 14.0, *) {
            authStatus = locationManager.authorizationStatus
        } else {
            authStatus = CLLocationManager.authorizationStatus()
        }
        
        // Check permissions based on device type
        let hasPermission = isSimulator ? 
            (authStatus == .authorizedWhenInUse || authStatus == .authorizedAlways) :
            (authStatus == .authorizedAlways)
        
        guard hasPermission else {
            print("Insufficient location permissions. Required: \(isSimulator ? "When in use" : "Always")")
            return
        }
        
        isTracking = true
        
        if isSimulator {
            print("Starting location tracking in simulator mode")
            // In simulator, only use standard location updates
            locationManager.startUpdatingLocation()
        } else {
            print("Starting location tracking on real device")
            // On real device, use both significant location changes and standard updates
            if CLLocationManager.significantLocationChangeMonitoringAvailable() {
                locationManager.startMonitoringSignificantLocationChanges()
            }
            locationManager.startUpdatingLocation()
        }
        
        // Start timer for periodic updates
        startPeriodicUpdates()
        
        print("Background location tracking started successfully")
    }
    
    func stopBackgroundTracking() {
        guard isTracking else { 
            print("Location tracking not running")
            return 
        }
        
        isTracking = false
        
        if isSimulator {
            locationManager.stopUpdatingLocation()
        } else {
            if CLLocationManager.significantLocationChangeMonitoringAvailable() {
                locationManager.stopMonitoringSignificantLocationChanges()
            }
            locationManager.stopUpdatingLocation()
        }
        
        timer?.invalidate()
        timer = nil
        
        endBackgroundTask()
        
        // Notify Flutter
        DispatchQueue.main.async {
            self.methodChannel.invokeMethod("onServiceStopped", arguments: nil)
        }
        
        print("Background location tracking stopped")
    }
    
    private func startPeriodicUpdates() {
        timer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            self?.requestLocationUpdate()
        }
    }
    
    private func requestLocationUpdate() {
        if isSimulator {
            // In simulator, location updates are already running via startUpdatingLocation
            print("Periodic location update requested (Simulator)")
        } else {
            if #available(iOS 9.0, *) {
                locationManager.requestLocation()
            }
        }
    }
    
    func handleAppDidEnterBackground() {
        if isTracking && !isSimulator {
            startBackgroundTask()
        }
    }
    
    func handleAppWillEnterForeground() {
        if !isSimulator {
            endBackgroundTask()
        }
    }
    
    private func startBackgroundTask() {
        guard !isSimulator else { return }
        
        backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
            self?.endBackgroundTask()
        }
    }
    
    private func endBackgroundTask() {
        guard !isSimulator else { return }
        
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }
}

// MARK: - CLLocationManagerDelegate
extension BackgroundLocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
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
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        print("Location authorization changed to: \(status.rawValue) [Simulator: \(isSimulator)]")
        
        switch status {
        case .authorizedAlways:
            print("Always location permission granted")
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
                // Don't stop tracking for this error, just log it
            case .denied:
                print("Location services are disabled")
                stopBackgroundTracking()
            case .network:
                print("Network error occurred")
                // Don't stop tracking, just log the network error
            default:
                print("Other location error: \(clError.localizedDescription)")
            }
        }
    }
}