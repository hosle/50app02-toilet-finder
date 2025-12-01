import Flutter
import UIKit
import MapKit
import CoreLocation

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Register MapKit platform view factory
    let controller = window?.rootViewController as! FlutterViewController
    let mapKitFactory = MapKitViewFactory(messenger: controller.binaryMessenger)
    registrar(forPlugin: "MapKitPlugin")?.register(
      mapKitFactory,
      withId: "sg_toilet_finder/mapkit"
    )
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// MARK: - MapKit Platform View Implementation
