# Firebase Setup Guide for SpendWise

## Step-by-Step Firebase Configuration

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or select an existing project
3. Follow the setup wizard:
   - Enter project name: "SpendWise" (or your preferred name)
   - Enable/disable Google Analytics (optional)
   - Click "Create project"

### 2. Add Android App to Firebase

1. In Firebase Console, click the Android icon (or "Add app")
2. Fill in the details:
   - **Android package name**: `com.example.mobile`
   - **App nickname**: SpendWise (optional)
   - **Debug signing certificate SHA-1**: (We'll get this next)
3. Click "Register app"

### 2b. Add iOS App to Firebase (For iOS Support)

1. In Firebase Console, click the iOS icon (or "Add app" again)
2. Fill in the details:
   - **iOS bundle ID**: `com.example.mobile`
   - **App nickname**: SpendWise iOS (optional)
   - **App Store ID**: (optional, for App Store listing)
3. Click "Register app"

### 3. Download Configuration Files

**For Android:**
1. Download the `google-services.json` file
2. Place it in: `android/app/google-services.json`
3. Replace the placeholder file

**For iOS:**
1. Download the `GoogleService-Info.plist` file
2. Place it in: `ios/Runner/GoogleService-Info.plist`
3. Replace the placeholder file
4. **Important**: Open the downloaded `GoogleService-Info.plist` and copy the `REVERSED_CLIENT_ID` value
5. Update `ios/Runner/Info.plist` with the URL scheme (already configured, but verify it matches your REVERSED_CLIENT_ID)

### 4. Get SHA-1 Certificate Fingerprint

**For Debug Keystore (Development):**

**Windows:**
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

**Mac/Linux:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy the SHA-1 value (it looks like: `AA:BB:CC:DD:...`)

### 5. Add SHA-1 to Firebase

1. In Firebase Console, go to Project Settings
2. Scroll down to "Your apps" section
3. Select your Android app
4. Click "Add fingerprint"
5. Paste your SHA-1 value
6. Click "Save"

### 6. Enable Authentication Methods

1. In Firebase Console, go to **Authentication**
2. Click "Get started" (if first time)
3. Go to **Sign-in method** tab
4. Enable the following providers:

   **Email/Password:**
   - Click "Email/Password"
   - Toggle "Enable"
   - Click "Save"

   **Google:**
   - Click "Google"
   - Toggle "Enable"
   - Enter a project support email
   - Click "Save"

### 7. Configure OAuth Consent Screen (for Google Sign-In)

**Required for both Android and iOS:**

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Navigate to "APIs & Services" → "OAuth consent screen"
4. Choose "External" user type
5. Fill in required information:
   - App name: SpendWise
   - User support email: Your email
   - Developer contact: Your email
6. Add scopes (default is fine)
7. Add test users (your email) if in testing mode
8. Save and continue through the steps

### 7b. iOS-Specific Google Sign-In Setup

**Configure URL Scheme in Xcode:**

1. Open `ios/Runner.xcworkspace` in Xcode (not .xcodeproj)
2. Select the `Runner` project in the left sidebar
3. Select the `Runner` target
4. Go to the "Info" tab
5. Expand "URL Types"
6. If not already present, click "+" to add a new URL Type
7. Set the URL Scheme to your `REVERSED_CLIENT_ID` from `GoogleService-Info.plist`
   - Format: `com.googleusercontent.apps.YOUR_CLIENT_ID`
   - You can find this in the downloaded `GoogleService-Info.plist` file

**Note:** The Info.plist has been pre-configured to use `$(REVERSED_CLIENT_ID)`, which should work automatically if you've added the GoogleService-Info.plist file properly. However, you may need to verify in Xcode.

### 8. Install iOS Dependencies

**For iOS development, install CocoaPods dependencies:**

1. Navigate to the `ios` directory:
   ```bash
   cd ios
   ```

2. Install pods:
   ```bash
   pod install
   ```

3. Navigate back to project root:
   ```bash
   cd ..
   ```

**Note:** If you don't have CocoaPods installed:
```bash
sudo gem install cocoapods
```

### 9. Update Application ID (Optional - Recommended)

**For Android:**

If you want to use your own package name instead of `com.example.mobile`:

1. **Update `android/app/build.gradle.kts`:**
   ```kotlin
   applicationId = "com.yourcompany.spendwise"
   ```

2. **Update package structure:**
   - Create new package structure in `android/app/src/main/kotlin/`
   - Move MainActivity.kt to new package location
   - Update package declaration in MainActivity.kt

3. **Update Firebase:**
   - Remove old Android app from Firebase
   - Add new Android app with new package name
   - Download new `google-services.json`

**For iOS:**

If you want to use your own bundle ID instead of `com.example.mobile`:

1. **Update Bundle Identifier in Xcode:**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Select `Runner` project → `Runner` target
   - Go to "Signing & Capabilities" tab
   - Change Bundle Identifier to your desired ID (e.g., `com.yourcompany.spendwise`)

2. **Or update `ios/Runner.xcodeproj/project.pbxproj`:**
   - Find `PRODUCT_BUNDLE_IDENTIFIER` entries
   - Replace `com.example.mobile` with your bundle ID

3. **Update Firebase:**
   - Remove old iOS app from Firebase
   - Add new iOS app with new bundle ID
   - Download new `GoogleService-Info.plist`

### 10. Verify Setup

**For Android:**
```bash
flutter clean
flutter pub get
flutter run
```

**For iOS:**
```bash
flutter clean
flutter pub get
cd ios
pod install
cd ..
flutter run
```

**Or run on specific device:**
```bash
# Android
flutter run -d android

# iOS (requires Mac and Xcode)
flutter run -d ios
```

The app should:
- ✅ Initialize Firebase without errors
- ✅ Show the Splash screen
- ✅ Allow email/password sign up
- ✅ Allow email/password sign in
- ✅ Allow Google Sign-In (after configuration)

### Troubleshooting

**Firebase Initialization Error (Android):**
- Verify `google-services.json` is in `android/app/`
- Check that package name matches Firebase app configuration
- Ensure Google Services plugin is applied in `build.gradle.kts`

**Firebase Initialization Error (iOS):**
- Verify `GoogleService-Info.plist` is in `ios/Runner/`
- Check that bundle ID matches Firebase app configuration
- Ensure `GoogleService-Info.plist` is added to Xcode project (drag into Xcode if needed)
- Run `pod install` in the `ios` directory
- In Xcode, verify the file is included in the "Copy Bundle Resources" build phase

**Google Sign-In Not Working (Android):**
- Verify SHA-1 is added to Firebase project settings
- Check OAuth consent screen is configured
- Ensure Google Sign-In is enabled in Firebase Authentication
- For release builds, add release keystore SHA-1 as well

**Google Sign-In Not Working (iOS):**
- Verify URL scheme is configured in `Info.plist` (should use `REVERSED_CLIENT_ID`)
- Check that `REVERSED_CLIENT_ID` matches the value in `GoogleService-Info.plist`
- Ensure Google Sign-In is enabled in Firebase Authentication
- Verify OAuth consent screen is configured
- Make sure you're running on a physical device or simulator (not just building)
- Check that the URL scheme in Xcode matches the REVERSED_CLIENT_ID

**Email/Password Authentication Error:**
- Verify Email/Password is enabled in Firebase Console
- Check email format is valid
- Ensure password meets Firebase requirements (min 6 characters)

**Build Errors (Android):**
- Run `flutter clean` and `flutter pub get`
- Verify all dependencies in `pubspec.yaml` are compatible
- Check Android SDK version is compatible (minSdk 21+)

**Build Errors (iOS):**
- Run `flutter clean`, `flutter pub get`, then `cd ios && pod install`
- Open `ios/Runner.xcworkspace` (not .xcodeproj) in Xcode
- Clean build folder in Xcode: Product → Clean Build Folder (Shift+Cmd+K)
- Verify deployment target is iOS 12.0 or higher
- Check that CocoaPods are installed: `pod --version`

### Production Build

For production release:

1. **Create Release Keystore:**
   ```bash
   keytool -genkey -v -keystore ~/spendwise-release.keystore -alias spendwise -keyalg RSA -keysize 2048 -validity 10000
   ```

2. **Get Release SHA-1:**
   ```bash
   keytool -list -v -keystore ~/spendwise-release.keystore -alias spendwise
   ```

3. **Add Release SHA-1 to Firebase:**
   - Same as step 5 above, but use release SHA-1

4. **Configure signing in `android/app/build.gradle.kts`:**
   ```kotlin
   signingConfigs {
       create("release") {
           storeFile = file("path/to/keystore")
           storePassword = "your-password"
           keyAlias = "spendwise"
           keyPassword = "your-password"
       }
   }
   
   buildTypes {
       release {
           signingConfig = signingConfigs.getByName("release")
       }
   }
   ```

---

**Need Help?** Check the main README.md or Flutter/Firebase documentation.
