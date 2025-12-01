# Fix: Cannot find 'MapKitViewFactory' in scope

## Problem

```
Swift Compiler Error (Xcode): Cannot find 'MapKitViewFactory' in scope
/Users/henrytan/cursor-projects/sg_toilet_finder/ios/Runner/AppDelegate.swift:14:24
```

## Cause

The `MapKitViewController.swift` file exists in the `ios/Runner/` directory but hasn't been added to the Xcode project's build target.

## Solution

### Option 1: Add File in Xcode (Recommended)

1. **Open the project in Xcode:**
   ```bash
   cd /Users/henrytan/cursor-projects/sg_toilet_finder
   open ios/Runner.xcworkspace
   ```

2. **Add the file to the project:**
   - In Xcode's Project Navigator (left sidebar), right-click on the "Runner" folder
   - Select **"Add Files to Runner..."**
   - Navigate to: `ios/Runner/MapKitViewController.swift`
   - **Important checkboxes:**
     - ✅ **"Copy items if needed"** (leave unchecked, file is already there)
     - ✅ **"Create groups"** (should be selected)
     - ✅ **"Add to targets: Runner"** (MUST be checked)
   - Click **"Add"**

3. **Verify the file is added:**
   - In Project Navigator, you should see `MapKitViewController.swift` under the Runner folder
   - Click on the file and check the "Target Membership" in the right panel
   - Ensure "Runner" target is checked ✅

4. **Clean and build:**
   - In Xcode: Product → Clean Build Folder (Cmd+Shift+K)
   - Product → Build (Cmd+B)

### Option 2: Use Terminal to Add File

Run this command to add the file to the Xcode project:

```bash
cd /Users/henrytan/cursor-projects/sg_toilet_finder/ios

# This will add the file reference to the project
ruby -e "
require 'xcodeproj'
project_path = 'Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first
file_ref = project.main_group.find_file_by_path('Runner/MapKitViewController.swift') || 
           project.main_group['Runner'].new_file('Runner/MapKitViewController.swift')
target.source_build_phase.add_file_reference(file_ref)
project.save
"
```

**Note:** This requires the `xcodeproj` gem. Install it if needed:
```bash
gem install xcodeproj
```

### Option 3: Quick Fix - Comment Out MapKit Registration

If you want to build immediately without iOS MapKit, temporarily comment out the MapKit code:

```swift
// ios/Runner/AppDelegate.swift

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // TODO: Uncomment after adding MapKitViewController.swift to Xcode project
    /*
    // Register MapKit platform view factory
    let controller = window?.rootViewController as! FlutterViewController
    let mapKitFactory = MapKitViewFactory(messenger: controller.binaryMessenger)
    registrar(forPlugin: "MapKitPlugin")?.register(
      mapKitFactory,
      withId: "sg_toilet_finder/mapkit"
    )
    */
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

This way the app will:
- ✅ Build and run on Android (Google Maps)
- ✅ Build on iOS but won't have MapKit (will show fallback message)
- ⚠️ You can add MapKit support later by uncommenting

## Verification

After adding the file, verify it's included:

```bash
# Check if file is in project
grep -r "MapKitViewController.swift" ios/Runner.xcodeproj/project.pbxproj
```

You should see output showing the file is referenced in the project.

## Alternative: Start Fresh

If none of the above works, rebuild the iOS project:

```bash
cd /Users/henrytan/cursor-projects/sg_toilet_finder

# Clean everything
flutter clean
rm -rf ios/Pods ios/Podfile.lock ios/.symlinks ios/Flutter/Flutter.framework

# Reinstall
flutter pub get
cd ios && pod install && cd ..

# Then add MapKitViewController.swift in Xcode (Option 1 above)
```

## Why This Happens

When creating Swift files outside of Xcode (via text editor or terminal), they don't automatically get added to the Xcode project's build configuration. The file exists on disk but Xcode doesn't know to compile it.

## Recommended Approach

**Use Option 1** - Adding the file in Xcode ensures:
- File is properly linked to the build target
- Build phases are correctly configured  
- Target membership is set
- No manual project.pbxproj editing needed

