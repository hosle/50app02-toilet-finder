import UIKit
import MapKit
import CoreLocation

/// Native iOS MapKit view controller for Flutter integration
/// Following Apple's MKMapView documentation: https://developer.apple.com/documentation/mapkit/mkmapview
class MapKitViewController: NSObject, FlutterPlatformView {
    private var mapView: MKMapView
    private let locationManager = CLLocationManager()
    private var methodChannel: FlutterMethodChannel?
    
    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        // Initialize MKMapView with frame
        mapView = MKMapView(frame: frame)
        super.init()
        
        // Setup method channel for communication with Flutter
        if let messenger = messenger {
            methodChannel = FlutterMethodChannel(
                name: "sg_toilet_finder/mapkit_\(viewId)",
                binaryMessenger: messenger
            )
            methodChannel?.setMethodCallHandler(handle)
        }
        
        // Configure map view following MKMapView best practices
        setupMapView()
        
        // Setup location manager
        setupLocationManager()
        
        // Request location and center map
        requestLocationAndCenter()
    }
    
    func view() -> UIView {
        return mapView
    }
    
    /// Setup MKMapView with default configuration
    private func setupMapView() {
        // Enable user location display
        mapView.showsUserLocation = true
        
        // Enable zoom controls
        mapView.isZoomEnabled = true
        
        // Enable scroll/pan
        mapView.isScrollEnabled = true
        
        // Enable rotation
        mapView.isRotateEnabled = true
        
        // Show compass
        mapView.showsCompass = true
        
        // Show scale
        mapView.showsScale = true
        
        // Show user location button (iOS 13+)
        if #available(iOS 13.0, *) {
            let button = MKUserTrackingButton(mapView: mapView)
            button.translatesAutoresizingMaskIntoConstraints = false
            mapView.addSubview(button)
            
            // Position button in top-right corner
            NSLayoutConstraint.activate([
                button.trailingAnchor.constraint(equalTo: mapView.trailingAnchor, constant: -16),
                button.topAnchor.constraint(equalTo: mapView.topAnchor, constant: 16)
            ])
        }
        
        // Set map type to standard
        mapView.mapType = .standard
        
        // Set delegate
        mapView.delegate = self
        
        // Set initial region to Singapore
        let singaporeCoordinate = CLLocationCoordinate2D(latitude: 1.3521, longitude: 103.8198)
        let region = MKCoordinateRegion(
            center: singaporeCoordinate,
            latitudinalMeters: 10000,
            longitudinalMeters: 10000
        )
        mapView.setRegion(region, animated: false)
    }
    
    /// Setup location manager for getting user's current location
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    /// Request location permission and center map on user location
    private func requestLocationAndCenter() {
        // Check authorization status
        let status = locationManager.authorizationStatus
        
        switch status {
        case .notDetermined:
            // Request permission
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            // Start updating location
            locationManager.startUpdatingLocation()
            
            // Set user tracking mode to follow with heading
            mapView.userTrackingMode = .followWithHeading
        case .denied, .restricted:
            print("Location access denied or restricted")
            // Notify Flutter
            methodChannel?.invokeMethod("onLocationPermissionDenied", arguments: nil)
        @unknown default:
            break
        }
    }
    
    /// Handle method calls from Flutter
    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getCurrentLocation":
            if let location = locationManager.location {
                let locationData: [String: Any] = [
                    "latitude": location.coordinate.latitude,
                    "longitude": location.coordinate.longitude
                ]
                result(locationData)
            } else {
                result(FlutterError(
                    code: "LOCATION_UNAVAILABLE",
                    message: "Current location is not available",
                    details: nil
                ))
            }
            
        case "addMarker":
            if let args = call.arguments as? [String: Any],
               let lat = args["latitude"] as? Double,
               let lng = args["longitude"] as? Double {
                addMarker(latitude: lat, longitude: lng, title: args["title"] as? String)
                result(nil)
            } else {
                result(FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Invalid marker arguments",
                    details: nil
                ))
            }
            
        case "centerOnLocation":
            if let args = call.arguments as? [String: Any],
               let lat = args["latitude"] as? Double,
               let lng = args["longitude"] as? Double {
                let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
                let region = MKCoordinateRegion(
                    center: coordinate,
                    latitudinalMeters: 1000,
                    longitudinalMeters: 1000
                )
                mapView.setRegion(region, animated: true)
                result(nil)
            } else {
                result(FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Invalid location arguments",
                    details: nil
                ))
            }
            
        case "setMapType":
            if let args = call.arguments as? [String: Any],
               let type = args["type"] as? String {
                switch type {
                case "standard":
                    mapView.mapType = .standard
                case "satellite":
                    mapView.mapType = .satellite
                case "hybrid":
                    mapView.mapType = .hybrid
                default:
                    mapView.mapType = .standard
                }
                result(nil)
            } else {
                result(FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Invalid map type",
                    details: nil
                ))
            }
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    /// Add a marker (annotation) to the map
    private func addMarker(latitude: Double, longitude: Double, title: String?) {
        let annotation = MKPointAnnotation()
        annotation.coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        annotation.title = title ?? "Location"
        mapView.addAnnotation(annotation)
    }
}

// MARK: - MKMapViewDelegate
extension MapKitViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, didUpdate userLocation: MKUserLocation) {
        // Notify Flutter when user location updates
        let locationData: [String: Any] = [
            "latitude": userLocation.coordinate.latitude,
            "longitude": userLocation.coordinate.longitude
        ]
        methodChannel?.invokeMethod("onLocationUpdate", arguments: locationData)
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        // Don't customize the user location annotation
        if annotation is MKUserLocation {
            return nil
        }
        
        // Reuse annotation views for performance
        let identifier = "MarkerAnnotation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
        
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
        } else {
            annotationView?.annotation = annotation
        }
        
        return annotationView
    }
}

// MARK: - CLLocationManagerDelegate
extension MapKitViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // Center map on user location with animation
        let region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: 1000,
            longitudinalMeters: 1000
        )
        mapView.setRegion(region, animated: true)
        
        // Stop updating location after first update to save battery
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            mapView.userTrackingMode = .follow
            methodChannel?.invokeMethod("onLocationPermissionGranted", arguments: nil)
        case .denied, .restricted:
            methodChannel?.invokeMethod("onLocationPermissionDenied", arguments: nil)
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location manager error: \(error.localizedDescription)")
        methodChannel?.invokeMethod("onLocationError", arguments: error.localizedDescription)
    }
}

/// Factory for creating MapKitViewController instances
public class MapKitViewFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger
    
    init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }
    
    public func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        return MapKitViewController(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger
        )
    }
    
    public func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        return FlutterStandardMessageCodec.sharedInstance()
    }
}

