# Location Feature Implementation

## Overview

The app now automatically requests location permission and centers the map on your current location when launched.

## What Was Added

### 1. Dependencies (`pubspec.yaml`)

```yaml
dependencies:
  google_maps_flutter: ^2.5.0    # Google Maps widget
  geolocator: ^10.1.0             # Get device location
  permission_handler: ^11.0.1     # Request runtime permissions
```

### 2. Location Features in `map_screen.dart`

#### On Launch:
1. ✅ **Check if location services are enabled**
2. ✅ **Request location permission** using `permission_handler`
3. ✅ **Get current GPS position** using `geolocator`
4. ✅ **Animate camera to current location** (zoom level 15)
5. ✅ **Add blue marker** at your current location
6. ✅ **Show loading indicator** while getting location

#### User Interface:
- **Loading overlay** with status message while fetching location
- **Refresh button** in app bar (location icon) to re-request location
- **Permission dialogs** with option to open app settings if denied

#### Error Handling:
- Location services disabled → Shows dialog prompting user to enable
- Permission denied → Shows dialog explaining why permission is needed
- Permission permanently denied → Directs user to app settings
- Location fetch error → Displays error message

## How It Works

### Automatic Location Flow

```
App Launch
    ↓
Check Location Services
    ↓
Request Permission
    ↓
Get Current Position (GPS)
    ↓
Animate Camera to Location
    ↓
Add Marker at Current Location
    ↓
Show Map
```

### Code Structure

```dart
_MapScreenState:
  - _currentLocation: LatLng?          // Stores user's location
  - _isLoading: bool                   // Shows/hides loading overlay
  - _statusMessage: String             // Status text in loading overlay
  
  Methods:
  - _requestLocationAndNavigate()      // Main location flow
  - _addCurrentLocationMarker()        // Adds blue marker
  - _showLocationDialog()              // Permission dialogs
  - _onMapCreated()                    // Map initialization
```

## Testing the Feature

### On Android Device/Emulator:

1. **First Launch:**
   - Permission dialog appears
   - Tap "Allow" (or "While using the app")
   - Loading indicator shows "Getting your location..."
   - Map animates to your current position
   - Blue marker appears at your location

2. **If Permission Denied:**
   - Dialog appears explaining why permission is needed
   - Option to open Settings to enable permission

3. **Refresh Location:**
   - Tap location icon (📍) in app bar
   - App re-fetches your current position
   - Camera animates to new location

### Android Emulator Location Testing:

In Android Emulator, you can set a fake location:
1. Open Extended Controls (⋯ button)
2. Go to "Location" tab
3. Enter coordinates (e.g., Singapore: 1.3521, 103.8198)
4. Click "Send"

## Permissions Required

### AndroidManifest.xml (Already Configured)

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### iOS Info.plist (Already Configured)

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location to show nearby toilets on the map.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs access to your location to show nearby toilets on the map.</string>
```

## Key Features

### 🎯 Automatic Location on Launch
The app automatically requests permission and navigates to your location without any button press.

### 🔄 Refresh Location
Tap the location icon in the app bar to update your position.

### 📍 Current Location Marker
A blue marker with "You are here" shows your exact position.

### ⚡ Loading States
Users see a loading indicator with status messages while location is being fetched.

### 🛡️ Permission Handling
- Clear dialogs explaining why permission is needed
- Direct link to app settings if permission is permanently denied
- Graceful fallback to Singapore center if location unavailable

### 🗺️ My Location Button
The built-in Google Maps "My Location" button (bottom-right) is also enabled for quick re-centering.

## Next Steps

You can enhance this further by:
1. **Real-time location tracking** - Update marker as user moves
2. **Find nearby toilets** - Search for toilets near current location
3. **Navigation** - Route from current location to selected toilet
4. **Geofencing** - Notify when user is near a toilet
5. **Location history** - Track visited toilets

## Troubleshooting

### Map doesn't center on my location
- Check that location permission is granted
- Verify GPS is enabled on device
- Check console for error messages

### Permission dialog doesn't appear
- Uninstall and reinstall the app
- Clear app data in device settings

### Location is inaccurate
- Ensure GPS (not just Wi-Fi) location is enabled
- Wait a few seconds for GPS to acquire satellites
- Use `LocationAccuracy.high` (already set in code)

## Resources

- [Geolocator Package](https://pub.dev/packages/geolocator)
- [Permission Handler Package](https://pub.dev/packages/permission_handler)
- [Google Maps Flutter Plugin](https://pub.dev/packages/google_maps_flutter)

