import UIKit
import Flutter
import flutter_background_service_ios
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GMSServices.provideAPIKey("AIzaSyDudO3HyvNvrPtuUvbCa4qme_CCIPbQlY8")
        
        // Register Flutter plugins first
        GeneratedPluginRegistrant.register(with: self)
        
        // Configure background service
        SwiftFlutterBackgroundServicePlugin.taskIdentifier = "com.school.book.app.background"
        
        // Request background refresh capability
        UIApplication.shared.setMinimumBackgroundFetchInterval(UIApplication.backgroundFetchIntervalMinimum)
        
        // Request location manager delegate setup
        self.setupLocationManager()
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func setupLocationManager() {
        // This helps maintain location updates even when app is terminated
    }
    
    // Handle background fetch
    override func application(
        _ application: UIApplication,
        performFetchWithCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        // This will be called when iOS gives background execution time
        completionHandler(.newData)
    }
    
    // Handle background processing
    override func application(
        _ application: UIApplication,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(true)
    }
}