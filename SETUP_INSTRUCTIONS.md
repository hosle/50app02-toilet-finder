# SG Toilet Finder - Google Maps Setup Instructions

This guide will help you set up Google Maps for your Flutter app following the [Google Maps Platform 101 Android guide](https://developers.google.com/codelabs/maps-platform/maps-platform-101-android#3).

## Prerequisites

✅ Already completed:
- Google Maps Flutter package added to `pubspec.yaml`
- Android permissions configured in `AndroidManifest.xml`
- iOS location permissions added to `Info.plist`
- Secrets Gradle Plugin configured for secure API key management
- Full-screen map page created and set as home screen

## Setup Steps

### 1. Get Your Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS** (if building for iOS)
4. Go to **Credentials** page
5. Click **Create Credentials** → **API Key**
6. Copy your API key

For detailed instructions, see: https://developers.google.com/maps/documentation/android-sdk/get-api-key

### 2. Add Your API Key to the Project

Open the file `android/local.properties` and replace `YOUR_API_KEY_HERE` with your actual API key:

```properties
GOOGLE_MAPS_API_KEY=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

**Important:** Never commit `local.properties` to version control. It's already added to `.gitignore`.

### 3. Run the App

```bash
# Clean the project first (recommended after configuration changes)
flutter clean

# Get dependencies
flutter pub get

# Run on Android
flutter run

# Or run on iOS
flutter run -d ios
```

## Project Structure

```
lib/
├── main.dart          # App entry point, launches MapScreen
└── map_screen.dart    # Full-screen Google Map widget

android/
├── app/
│   ├── build.gradle.kts                    # Secrets Gradle Plugin configured
│   └── src/main/
│       ├── AndroidManifest.xml             # API key & permissions configured
│       └── kotlin/com/hosle/toiletfinder/
│           └── MainActivity.kt             # Flutter activity
├── settings.gradle.kts                     # Secrets plugin dependency
└── local.properties                        # API key goes here (gitignored)

ios/
└── Runner/
    └── Info.plist                          # Location permissions configured
```

## Features Implemented

### MapScreen Widget (`lib/map_screen.dart`)

Based on the [Google Maps Platform guide](https://developers.google.com/codelabs/maps-platform/maps-platform-101-android#3), the map includes:

- ✅ Full-screen Google Map
- ✅ **Auto-request location permission on launch**
- ✅ **Automatically centers on your current location**
- ✅ **Blue marker at your current location**
- ✅ Loading indicator while getting location
- ✅ Refresh location button in app bar
- ✅ Permission dialog with settings link
- ✅ My Location button enabled
- ✅ Zoom controls
- ✅ Compass enabled
- ✅ Normal map type

### Android Configuration

Following the guide's setup instructions:
- ✅ Permissions: `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`
- ✅ API key injected via Secrets Gradle Plugin (secure method)
- ✅ Dependencies added:
  - `google_maps_flutter` - Google Maps widget
  - `geolocator` - Get device location
  - `permission_handler` - Request runtime permissions

### iOS Configuration

- ✅ Location usage descriptions added to `Info.plist`
- ✅ Ready for iOS builds

## Next Steps

You can now extend the map with additional features from the guide:

1. **Add Custom Markers** - Display toilet locations
2. **Clustering** - Group nearby markers
3. **Info Windows** - Show details when tapping markers
4. **Polylines & Polygons** - Draw routes or areas
5. **Camera Control** - Programmatic map navigation
6. **Maps KTX** - Use Kotlin extensions (if adding native Android code)

## Troubleshooting

### Map shows "For development purposes only" watermark
- Your API key needs to be properly configured
- Make sure you've enabled **Maps SDK for Android** in Google Cloud Console
- Check that `GOOGLE_MAPS_API_KEY` is correctly set in `local.properties`

### App crashes on launch
- Run `flutter clean` and `flutter pub get`
- Verify all permissions are in `AndroidManifest.xml`
- Check that the API key is valid

### Blank map (no tiles loading)
- Check your internet connection
- Verify the API key is correct
- Ensure billing is enabled for your Google Cloud project

## Resources

- [Google Maps Platform 101 Android Guide](https://developers.google.com/codelabs/maps-platform/maps-platform-101-android#3)
- [google_maps_flutter Package](https://pub.dev/packages/google_maps_flutter)
- [Google Maps Platform Documentation](https://developers.google.com/maps/documentation)
- [Protecting API Keys](https://developers.google.com/maps/api-security-best-practices)

## Security Note

The API key is stored in `local.properties` which is **gitignored** to prevent accidental exposure. The Secrets Gradle Plugin automatically injects it at build time. Never hardcode API keys in source files.

