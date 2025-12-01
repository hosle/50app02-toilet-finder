# Quick Start Guide

## Platform-Specific Maps

Your app now uses **different map implementations** based on platform:

### 📱 iOS → Native Apple MapKit
- Uses `MKMapView` from Apple's MapKit framework
- No API key needed
- Free, unlimited usage
- Follows [Apple's MKMapView guide](https://developer.apple.com/documentation/mapkit/mkmapview)

### 🤖 Android → Google Maps
- Uses `google_maps_flutter` plugin
- Requires Google Maps API key
- Already configured in your project

## Run the App

### iOS:
```bash
flutter run -d ios
```

### Android:
```bash
flutter run -d android
```

## What Happens on Launch

### iOS (MapKit):
1. App launches with native MKMapView
2. Permission dialog: "Allow location access?"
3. Map centers on your location
4. Blue dot shows your position
5. Location tracking button appears (top-right)

### Android (Google Maps):
1. App launches with Google Maps
2. Permission dialog: "Allow location access?"
3. Fetches GPS location with loading indicator
4. Map animates to your location
5. Blue marker placed at your position

## Key Features

### iOS MapKit Screen:
- **Map Type Switcher** (layers icon) - Standard/Satellite/Hybrid
- **Location Button** (📍 icon) - Get current location
- **Add Marker FAB** - Add sample marker
- **User Tracking Button** - Native iOS control (top-right)

### Android Google Maps Screen:
- **Location Button** (📍 icon) - Refresh location
- **My Location Button** - Google Maps control (bottom-right)
- **Loading Overlay** - Shows status while fetching location

## Files Overview

```
lib/
├── main.dart              # Platform detection
├── ios_map_screen.dart    # iOS MapKit UI
└── map_screen.dart        # Android Google Maps UI

ios/Runner/
├── MapKitViewController.swift  # Native MKMapView
└── AppDelegate.swift           # Platform view registration
```

## Testing

### iOS Simulator Location:
1. Run app on iOS simulator
2. Xcode → Debug → Location → Custom Location
3. Enter coordinates (e.g., Singapore: 1.3521, 103.8198)

### Android Emulator Location:
1. Run app on Android emulator
2. Extended Controls (⋯) → Location
3. Enter coordinates and click "Send"

## Common Issues

### iOS: Map doesn't show
- Open `ios/Runner.xcworkspace` in Xcode
- Check that `MapKitViewController.swift` is in project
- Clean: Product → Clean Build Folder
- Rebuild

### Android: API key error
- Add your API key to `android/local.properties`:
  ```
  GOOGLE_MAPS_API_KEY=YOUR_KEY_HERE
  ```
- Get key from: https://console.cloud.google.com/

### Permission denied
- iOS: Settings → Privacy → Location Services → SG Toilet Finder → While Using
- Android: Settings → Apps → SG Toilet Finder → Permissions → Location → Allow

## Next Steps

1. ✅ App is ready to run on both platforms
2. Add real toilet location data
3. Implement search functionality
4. Add navigation to selected toilet

## Documentation

- **IOS_MAPKIT_IMPLEMENTATION.md** - Detailed iOS MapKit guide
- **LOCATION_FEATURE.md** - Location services details
- **SETUP_INSTRUCTIONS.md** - Initial setup guide

## Support

If you encounter issues:
1. Check the documentation files above
2. Look for errors in console/Xcode
3. Try `flutter clean && flutter pub get`
4. Rebuild the app

