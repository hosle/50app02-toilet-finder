# iOS MapKit Implementation

## Overview

This project now uses **native Apple MapKit (MKMapView)** on iOS following [Apple's MKMapView documentation](https://developer.apple.com/documentation/mapkit/mkmapview), while keeping Google Maps on Android. This provides the best user experience on each platform.

## Architecture

### Platform-Specific Maps

```
┌─────────────────────────────────┐
│         Flutter App             │
│         (main.dart)             │
└────────────┬────────────────────┘
             │
    ┌────────┴────────┐
    │                 │
┌───▼────┐     ┌──────▼──────┐
│  iOS   │     │   Android   │
│ MapKit │     │ Google Maps │
└────────┘     └─────────────┘
```

### iOS: Native MKMapView
- Uses Apple's MapKit framework
- Platform view integration via Flutter
- Direct CLLocationManager for GPS

### Android: Google Maps
- Uses google_maps_flutter plugin
- Geolocator for location services

## Implementation Details

### 1. Native iOS Code (`MapKitViewController.swift`)

Following [Apple's MKMapView guide](https://developer.apple.com/documentation/mapkit/mkmapview), the implementation includes:

#### Core Features:
- ✅ **MKMapView** - Native iOS map display
- ✅ **CLLocationManager** - Location services and permissions
- ✅ **MKUserTrackingButton** - Built-in location tracking button (iOS 13+)
- ✅ **MKPointAnnotation** - Markers/pins on the map
- ✅ **MKMarkerAnnotationView** - Customizable marker views
- ✅ **Map Types** - Standard, Satellite, Hybrid

#### MKMapView Configuration:
```swift
mapView.showsUserLocation = true        // Show blue dot for user
mapView.isZoomEnabled = true            // Enable pinch zoom
mapView.isScrollEnabled = true          // Enable pan/drag
mapView.isRotateEnabled = true          // Enable rotation
mapView.showsCompass = true             // Show compass
mapView.showsScale = true               // Show scale bar
mapView.mapType = .standard             // Map style
```

#### Location Features:
- **Automatic permission request** on launch
- **High accuracy GPS** (`kCLLocationAccuracyBest`)
- **User tracking mode** with heading (`followWithHeading`)
- **Auto-center** on user location
- **Delegate callbacks** for location updates

#### Platform Channel Communication:
Flutter ↔ iOS communication via MethodChannel:

**From Flutter to iOS:**
- `getCurrentLocation` - Get current GPS coordinates
- `addMarker` - Add annotation to map
- `centerOnLocation` - Move camera to coordinates
- `setMapType` - Change map style

**From iOS to Flutter:**
- `onLocationUpdate` - Location changed
- `onLocationPermissionGranted` - Permission allowed
- `onLocationPermissionDenied` - Permission denied
- `onLocationError` - Location error occurred

### 2. Flutter Integration (`ios_map_screen.dart`)

#### UiKitView Widget:
Uses Flutter's platform view to embed native iOS views:
```dart
UiKitView(
  viewType: 'sg_toilet_finder/mapkit',
  onPlatformViewCreated: _onPlatformViewCreated,
)
```

#### Features:
- ✅ Map type selector (Standard/Satellite/Hybrid)
- ✅ Current location button
- ✅ Add marker button
- ✅ Loading indicator
- ✅ Status messages
- ✅ SnackBar notifications

### 3. AppDelegate Registration (`AppDelegate.swift`)

Registers the MapKit factory when app launches:
```swift
let mapKitFactory = MapKitViewFactory(messenger: controller.binaryMessenger)
registrar(forPlugin: "MapKitPlugin")?.register(
  mapKitFactory,
  withId: "sg_toilet_finder/mapkit"
)
```

### 4. Platform Detection (`main.dart`)

Automatically uses the correct map based on platform:
```dart
Widget _getPlatformMapScreen() {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const IOSMapScreen();      // Native MapKit
  } else {
    return const MapScreen();         // Google Maps
  }
}
```

## File Structure

```
sg_toilet_finder/
├── lib/
│   ├── main.dart                    # Platform detection & routing
│   ├── ios_map_screen.dart          # Flutter UI for iOS MapKit
│   └── map_screen.dart              # Android Google Maps
│
├── ios/
│   └── Runner/
│       ├── AppDelegate.swift        # MapKit factory registration
│       ├── MapKitViewController.swift # Native MKMapView implementation
│       └── Info.plist               # Location permissions
│
└── android/
    └── app/
        └── src/main/
            ├── AndroidManifest.xml  # Google Maps API key & permissions
            └── kotlin/...           # MainActivity
```

## Permissions

### iOS (Info.plist) - Already Configured ✅

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location to show nearby toilets on the map.</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs access to your location to show nearby toilets on the map.</string>
```

### Android (AndroidManifest.xml) - Already Configured ✅

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

## Usage

### Build & Run on iOS:

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run on iOS simulator
flutter run -d ios

# Or run on connected iPhone
flutter run -d iPhone
```

### iOS MapKit Features:

1. **Launch App** → Permission dialog appears
2. **Allow Location** → Map centers on your location
3. **Blue Dot** → Shows your current position
4. **Location Button** (top-right) → Re-center on your location
5. **Map Type Button** → Switch between Standard/Satellite/Hybrid
6. **Add Marker Button** (FAB) → Add pin at Singapore city center

### Testing on iOS Simulator:

The iOS Simulator can simulate locations:
1. Run the app on simulator
2. In Xcode menu: **Debug** → **Location** → Choose:
   - Apple (Cupertino, CA)
   - City Run (moving path)
   - Custom Location... (enter coordinates)

Or use preset locations:
- Singapore: 1.3521, 103.8198
- San Francisco: 37.7749, -122.4194

## MKMapView API Features Used

Following [Apple's documentation](https://developer.apple.com/documentation/mapkit/mkmapview):

### Properties:
- `showsUserLocation: Bool` - Display user's location
- `userTrackingMode: MKUserTrackingMode` - Follow user with/without heading
- `mapType: MKMapType` - Standard, satellite, hybrid
- `showsCompass: Bool` - Display compass control
- `showsScale: Bool` - Display scale bar
- `isZoomEnabled: Bool` - Enable zoom gestures
- `isScrollEnabled: Bool` - Enable pan gestures
- `isRotateEnabled: Bool` - Enable rotation gestures

### Methods:
- `setRegion(_:animated:)` - Move camera to region
- `addAnnotation(_:)` - Add marker/pin
- `removeAnnotation(_:)` - Remove marker

### Delegates:
- `mapView(_:didUpdate:)` - User location updated
- `mapView(_:viewFor:)` - Customize marker appearance

### Location Manager:
- `requestWhenInUseAuthorization()` - Request permission
- `startUpdatingLocation()` - Begin GPS updates
- `stopUpdatingLocation()` - Stop GPS (save battery)

## Advantages of Native MapKit on iOS

### Performance:
- ✅ **Native rendering** - Faster than web-based maps
- ✅ **Low memory** - Optimized for iOS devices
- ✅ **Smooth animations** - 60 FPS camera movements

### Integration:
- ✅ **System-level permissions** - Standard iOS dialogs
- ✅ **Native UI controls** - MKUserTrackingButton, compass, scale
- ✅ **Core Location** - Direct CLLocationManager access

### User Experience:
- ✅ **Familiar interface** - Same as Apple Maps
- ✅ **Consistent design** - Matches iOS design language
- ✅ **Offline support** - Some tiles cached by system

### No API Key Required:
- ✅ **Free to use** - No Google Maps API quota/billing
- ✅ **No rate limits** - Unlimited map loads
- ✅ **Privacy-focused** - Data stays on device

## Comparison: MapKit vs Google Maps

| Feature | iOS MapKit | Android Google Maps |
|---------|-----------|---------------------|
| **Cost** | Free | Requires API key |
| **Performance** | Native iOS | Web-based rendering |
| **Design** | Apple style | Google style |
| **Data** | Apple data | Google data |
| **Offline** | System cache | Limited |
| **Privacy** | On-device | Google servers |

## Adding Custom Features

### Add a Toilet Marker:

```dart
// In ios_map_screen.dart
Future<void> addToiletMarker(double lat, double lng, String name) async {
  await _methodChannel!.invokeMethod('addMarker', {
    'latitude': lat,
    'longitude': lng,
    'title': name,
  });
}
```

### Get User Location:

```dart
final location = await _methodChannel!.invokeMethod('getCurrentLocation');
final lat = location['latitude'];
final lng = location['longitude'];
```

### Change Map Type:

```dart
await _methodChannel!.invokeMethod('setMapType', {'type': 'satellite'});
```

## Troubleshooting

### Map doesn't appear on iOS
- Check that `MapKitViewController.swift` is included in Xcode project
- Verify AppDelegate registration code is correct
- Look for errors in Xcode console

### Location permission not requested
- Check Info.plist has location usage descriptions
- Verify CLLocationManager code is correct
- Uninstall and reinstall app to reset permissions

### Build errors in Xcode
- Open `ios/Runner.xcworkspace` in Xcode
- Clean build folder: Product → Clean Build Folder
- Build again: Product → Build

### Platform view not showing
- Check viewType matches: `'sg_toilet_finder/mapkit'`
- Verify factory is registered in AppDelegate
- Check console for error messages

## Future Enhancements

Potential features to add:

1. **Toilet markers** - Show public toilets on map
2. **Clustering** - Group nearby markers (MKClusterAnnotation)
3. **Navigation** - Route to selected toilet (MKDirections)
4. **Search** - Find toilets nearby (MKLocalSearch)
5. **Offline data** - Cache toilet locations
6. **User annotations** - Let users add toilets
7. **Filters** - Accessible, baby changing, etc.
8. **Reviews** - Rate toilet cleanliness

## Resources

- [Apple MKMapView Documentation](https://developer.apple.com/documentation/mapkit/mkmapview)
- [MapKit Tutorial](https://developer.apple.com/tutorials/app-dev-training)
- [Core Location Guide](https://developer.apple.com/documentation/corelocation)
- [Flutter Platform Views](https://docs.flutter.dev/platform-integration/platform-views)
- [Platform Channels](https://docs.flutter.dev/platform-integration/platform-channels)

## Summary

✅ **Native MKMapView** implemented on iOS following Apple's guide  
✅ **Platform channel** for Flutter ↔ iOS communication  
✅ **Automatic location** detection and centering  
✅ **Map type switching** (Standard/Satellite/Hybrid)  
✅ **User tracking button** (iOS 13+)  
✅ **Custom markers** support  
✅ **Google Maps** still used on Android  
✅ **Zero cost** - No API keys needed for MapKit

