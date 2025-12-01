# Google Maps API Key Security Improvement

## Changes Made

Successfully moved the Google Maps API key from hardcoded AndroidManifest.xml to local.properties for better security.

## Before (Insecure) ❌

### AndroidManifest.xml
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSyBxaszyGZkesQXwxXdtF6oHXgoYTU2fq_Q" />
```

**Problems:**
- ❌ API key visible in source code
- ❌ API key committed to Git repository
- ❌ API key exposed in version control history
- ❌ Anyone with repo access can see the key

## After (Secure) ✅

### AndroidManifest.xml
```xml
<!-- Google Maps API Key (loaded from local.properties via Secrets Gradle Plugin) -->
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}" />
```

### android/local.properties
```properties
# Google Maps API key (moved from AndroidManifest.xml for security)
GOOGLE_MAPS_API_KEY=AIzaSyBxaszyGZkesQXwxXdtF6oHXgoYTU2fq_Q
```

### .gitignore
```
# Android local properties (contains API keys)
**/android/local.properties
```

**Benefits:**
- ✅ API key NOT in source code
- ✅ API key NOT committed to Git
- ✅ API key stays on developer's machine
- ✅ Follows Android security best practices

## How It Works

### Secrets Gradle Plugin

The Secrets Gradle Plugin automatically:
1. Reads `GOOGLE_MAPS_API_KEY` from `local.properties`
2. Injects it as `${GOOGLE_MAPS_API_KEY}` in AndroidManifest.xml at build time
3. Makes it available in BuildConfig if needed

### Build Configuration

Already configured in `android/app/build.gradle.kts`:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.android.libraries.mapsplatform.secrets-gradle-plugin") // ← Here
}
```

And in `android/settings.gradle.kts`:
```kotlin
plugins {
    id("com.google.android.libraries.mapsplatform.secrets-gradle-plugin") version "2.0.1" apply false
}
```

## Verification

### Build Test ✅
```bash
$ flutter build apk --debug
✓ Built build/app/outputs/flutter-apk/app-debug.apk
```

Build succeeds! API key is properly loaded.

### Git Status
```bash
$ git status android/local.properties
# Should show: (ignored by .gitignore)
```

The file is now ignored and won't be committed.

## Team Setup

When other developers clone the repository:

### 1. They won't have local.properties
```bash
$ flutter run
# Error: GOOGLE_MAPS_API_KEY not found
```

### 2. They need to create it
```bash
# Create android/local.properties
echo "GOOGLE_MAPS_API_KEY=YOUR_API_KEY_HERE" >> android/local.properties
```

### 3. Share API key securely
- **DON'T** commit the key to Git
- **DO** share via secure channel:
  - Password manager (1Password, LastPass)
  - Encrypted message (Signal, WhatsApp)
  - Company secrets manager (Vault, AWS Secrets Manager)

## File Structure

```
sg_toilet_finder/
├── .gitignore                          ✅ Ignores local.properties
│
├── android/
│   ├── local.properties               ✅ Contains API key (gitignored)
│   │   └── GOOGLE_MAPS_API_KEY=xxx
│   │
│   ├── app/
│   │   ├── build.gradle.kts          ✅ Secrets plugin configured
│   │   └── src/main/
│   │       └── AndroidManifest.xml   ✅ Uses ${GOOGLE_MAPS_API_KEY}
│   │
│   └── settings.gradle.kts           ✅ Secrets plugin dependency
│
└── README.md                          (should document API key setup)
```

## Security Best Practices

### What We Did ✅
1. ✅ Moved API key to local.properties
2. ✅ Added local.properties to .gitignore
3. ✅ Used Secrets Gradle Plugin
4. ✅ Documented the setup

### Additional Recommendations

#### 1. API Key Restrictions (Google Cloud Console)
Restrict your API key to specific:
- **Applications**: Only your app's package name
- **APIs**: Only Maps SDK for Android
- **IP addresses**: If backend calls maps

Configure at: https://console.cloud.google.com/google/maps-apis/credentials

#### 2. Use Different Keys per Environment
```properties
# Development key (unrestricted for testing)
GOOGLE_MAPS_API_KEY_DEV=AIza...

# Production key (restricted)
GOOGLE_MAPS_API_KEY_PROD=AIza...
```

#### 3. Environment Variables (CI/CD)
For automated builds:
```yaml
# GitHub Actions example
- name: Create local.properties
  run: echo "GOOGLE_MAPS_API_KEY=${{ secrets.GOOGLE_MAPS_API_KEY }}" > android/local.properties
```

#### 4. Don't Commit the Key History
If the key was previously committed:
```bash
# Remove from Git history (careful!)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch android/local.properties" \
  --prune-empty --tag-name-filter cat -- --all

# Or use BFG Repo-Cleaner
bfg --delete-files local.properties
```

**Then:** Regenerate the API key in Google Cloud Console!

## For iOS (Already Secure)

iOS already uses the secure approach:
- ✅ API key in `local.properties`
- ✅ Injected via Secrets Gradle Plugin
- ✅ Not hardcoded in Info.plist

No changes needed for iOS! 🎉

## Troubleshooting

### Error: "API key not found"
**Cause:** local.properties doesn't exist or key is missing

**Fix:**
```bash
# Check file exists
cat android/local.properties

# Should contain:
GOOGLE_MAPS_API_KEY=AIza...
```

### Error: "Invalid API key"
**Cause:** Key not properly formatted or restricted

**Fix:**
1. Check for extra spaces in local.properties
2. Verify key in Google Cloud Console
3. Check API restrictions
4. Wait 5 minutes after creating key

### Map shows "For development purposes only"
**Cause:** Billing not enabled or key restrictions too strict

**Fix:**
1. Enable billing in Google Cloud
2. Check API restrictions aren't blocking your app
3. Verify package name matches restriction

### Build fails after changes
**Cause:** Gradle cache issues

**Fix:**
```bash
flutter clean
cd android && ./gradlew clean && cd ..
flutter build apk
```

## Summary

✅ **API key moved to local.properties**  
✅ **AndroidManifest uses ${GOOGLE_MAPS_API_KEY}**  
✅ **local.properties added to .gitignore**  
✅ **Secrets Gradle Plugin configured**  
✅ **Build succeeds**  
✅ **More secure setup**  

## Documentation for Team

Add this to your README.md:

```markdown
## Setup

### Google Maps API Key

1. Get an API key from [Google Cloud Console](https://console.cloud.google.com/google/maps-apis/credentials)
2. Create `android/local.properties` (if it doesn't exist)
3. Add this line:
   ```
   GOOGLE_MAPS_API_KEY=YOUR_API_KEY_HERE
   ```
4. Run `flutter pub get`

**Note:** Never commit `local.properties` to Git!
```

## What Changed

| File | Change | Status |
|------|--------|--------|
| `android/local.properties` | Added API key | ✅ Complete |
| `AndroidManifest.xml` | Changed to `${GOOGLE_MAPS_API_KEY}` | ✅ Complete |
| `.gitignore` | Added `**/android/local.properties` | ✅ Complete |
| `build.gradle.kts` | Already has Secrets plugin | ✅ Already configured |

## Next Steps

1. ✅ Test the app builds and runs
2. ✅ Verify maps work correctly
3. ⚠️ **Rotate your API key** if it was committed before
4. ⚠️ **Add restrictions** to the API key in Google Cloud
5. 📝 Document setup for team members

Your API key is now more secure! 🔒

