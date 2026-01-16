# iOS Setup Quick Start Guide

## Prerequisites ✅

- Mac computer (required for iOS development)
- Xcode 12.0 or later
- CocoaPods installed (`sudo gem install cocoapods`)
- Flutter SDK installed
- Apple Developer Account (for device testing and App Store)

## Quick Setup Steps 🚀

### 1. Install CocoaPods (if not already installed)
```bash
sudo gem install cocoapods
```

### 2. Install iOS Dependencies
```bash
cd ios
pod install
cd ..
```

**Important:** Always use `Runner.xcworkspace` (not `.xcodeproj`) after running `pod install`

### 3. Firebase Configuration for iOS

1. **Add iOS App to Firebase:**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Select your project
   - Click "Add app" → Select iOS
   - Bundle ID: `com.example.mobile` (or your bundle ID)
   - Download `GoogleService-Info.plist`

2. **Add GoogleService-Info.plist:**
   - Replace `ios/Runner/GoogleService-Info.plist` with downloaded file
   - **In Xcode:** Open `ios/Runner.xcworkspace`
   - Drag `GoogleService-Info.plist` into Xcode project (if not automatically detected)
   - Make sure it's added to the "Copy Bundle Resources" build phase

3. **Configure URL Scheme (for Google Sign-In):**
   - In Xcode, select `Runner` project → `Runner` target
   - Go to "Info" tab
   - Expand "URL Types"
   - Verify URL Scheme is set to `$(REVERSED_CLIENT_ID)`
   - Or manually set it to the REVERSED_CLIENT_ID value from GoogleService-Info.plist
   - Format: `com.googleusercontent.apps.YOUR_CLIENT_ID`

### 4. Enable Firebase Authentication

- In Firebase Console → Authentication
- Enable "Email/Password"
- Enable "Google" (OAuth consent screen required)

### 5. Run on iOS

**Simulator:**
```bash
flutter run -d ios
```

**Physical Device:**
- Connect iPhone via USB
- Trust the computer on iPhone
- Select device in Xcode or run: `flutter devices` then `flutter run -d <device-id>`
- You may need to configure code signing in Xcode (Signing & Capabilities tab)

## Common Issues & Solutions 🔧

### "Pod install" fails
```bash
cd ios
pod repo update
pod install --repo-update
cd ..
```

### "GoogleService-Info.plist not found" error
- Ensure the file is in `ios/Runner/` directory
- Verify it's added to Xcode project (check in Xcode's file navigator)
- Clean build: Product → Clean Build Folder (Shift+Cmd+K)

### Google Sign-In not working
- Verify URL scheme in Info.plist matches REVERSED_CLIENT_ID
- Check OAuth consent screen is configured in Google Cloud Console
- Ensure Google Sign-In is enabled in Firebase Console
- Try running on physical device instead of simulator

### Code signing errors
- Open `ios/Runner.xcworkspace` in Xcode
- Select `Runner` target → Signing & Capabilities
- Select your Team (requires Apple Developer Account)
- For development, automatic signing should work

### Build errors after pod install
```bash
flutter clean
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter pub get
```

## Testing Checklist ✅

- [ ] App launches without crashes
- [ ] Firebase initializes successfully
- [ ] Email/Password sign up works
- [ ] Email/Password sign in works
- [ ] Google Sign-In works (tap Google button)
- [ ] Transactions can be added
- [ ] Balance calculates correctly
- [ ] Charts display in Summary screen

## Next Steps 📝

- Configure app icons in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Update bundle identifier if needed (requires Firebase re-configuration)
- Set up App Store Connect for distribution
- Configure push notifications (if needed)
- Set up TestFlight for beta testing

## Additional Resources 📚

- [Flutter iOS Setup](https://docs.flutter.dev/get-started/install/macos)
- [Firebase iOS Setup](https://firebase.google.com/docs/ios/setup)
- [Google Sign-In iOS](https://developers.google.com/identity/sign-in/ios)
- [CocoaPods Guide](https://guides.cocoapods.org/)

---

For detailed Firebase setup, see [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
