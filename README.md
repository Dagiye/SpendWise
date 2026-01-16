# SpendWise 📱💼

A beautiful personal finance management app built with Flutter. Track your income and expenses with a warm, premium brownish wallet-inspired theme.

## Features ✨

- 🔐 **Firebase Authentication** (Android & iOS)
  - Email & Password Sign Up/Sign In
  - Google Sign-In (both platforms)
  - Secure authentication flow

- 💰 **Transaction Management**
  - Add income and expense transactions
  - Edit and delete transactions
  - Real-time balance calculation
  - Category-based organization

- 📊 **Analytics & Insights**
  - Daily and Weekly summaries
  - Interactive pie charts and bar charts
  - Category breakdown
  - Income vs Expense visualization

- 🎨 **Beautiful UI/UX**
  - Warm brownish color palette
  - Wallet-inspired design
  - Material 3 design system
  - Smooth animations and transitions

- ⚙️ **Settings**
  - Currency selection (Birr, USD, EUR, GBP)
  - User profile management
  - About and Privacy information

## Platform Support 📱

- **Android** ✅ (Primary platform, fully supported)
- **iOS** ✅ (Fully supported - requires Mac for development)
- Material 3 Design
- Clean Architecture
- Production-ready code

## Screens 📱

1. **Splash Screen** - App introduction with auth state check
2. **Sign In Screen** - Email/Password and Google Sign-In
3. **Sign Up Screen** - Create new account
4. **Home Screen** - Dashboard with balance, summaries, and recent transactions
5. **Add Transaction Screen** - Add or edit income/expense entries
6. **Summary Screen** - Daily and weekly analytics with charts
7. **Settings Screen** - App settings, currency, and logout

## Project Structure 📁

```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── models/
│   └── transaction.dart      # Transaction model
├── screens/
│   ├── splash_screen.dart
│   ├── sign_in_screen.dart
│   ├── sign_up_screen.dart
│   ├── home_screen.dart
│   ├── add_transaction_screen.dart
│   ├── summary_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── auth_service.dart     # Firebase Authentication service
│   └── transaction_service.dart  # Transaction management service
├── theme/
│   └── app_theme.dart        # App theme and color palette
└── widgets/
    ├── balance_card.dart     # Balance display card
    └── transaction_card.dart # Transaction list item card
```

## Setup Instructions 🚀

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Firebase account
- **For iOS**: Mac with Xcode 12+ and CocoaPods installed

### Step 1: Clone and Install Dependencies

```bash
cd mobile
flutter pub get
```

### Step 2: Firebase Setup

**For detailed setup instructions, see [FIREBASE_SETUP.md](FIREBASE_SETUP.md)**

#### Quick Setup:

1. **Create Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project or select existing one

2. **Add Android App**
   - Click "Add app" → Select Android
   - Package name: `com.example.mobile`
   - Download `google-services.json`
   - Replace `android/app/google-services.json` with downloaded file

3. **Add iOS App** (For iOS Support)
   - Click "Add app" → Select iOS
   - Bundle ID: `com.example.mobile`
   - Download `GoogleService-Info.plist`
   - Replace `ios/Runner/GoogleService-Info.plist` with downloaded file
   - Install CocoaPods: `cd ios && pod install && cd ..`

4. **Enable Authentication**
   - In Firebase Console, go to Authentication
   - Enable "Email/Password" authentication method
   - Enable "Google" authentication method
   - **Android**: Add your app's SHA-1 fingerprint (for Google Sign-In)
     - Get SHA-1: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
   - **iOS**: Configure URL scheme in Xcode (see FIREBASE_SETUP.md)

### Step 3: Google Sign-In Configuration

1. **Get SHA-1 Certificate Fingerprint**
   ```bash
   # For debug keystore (Windows)
   keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   
   # For debug keystore (Mac/Linux)
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

2. **Add SHA-1 to Firebase**
   - Go to Firebase Console → Project Settings
   - Under "Your apps", select your Android app
   - Click "Add fingerprint" and paste your SHA-1

3. **Configure OAuth Consent Screen**
   - Go to Google Cloud Console
   - Set up OAuth consent screen (if not already done)
   - Add your email as a test user

### Step 4: Update Application ID (Optional)

If you want to change the package name:

1. Update `android/app/build.gradle.kts`:
   ```kotlin
   applicationId = "com.yourcompany.spendwise"
   ```

2. Update package name in `AndroidManifest.xml`

3. Update Firebase configuration accordingly

### Step 5: Run the App

**Android:**
```bash
flutter run
# or
flutter run -d android
```

**iOS (requires Mac):**
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

## Color Palette 🎨

The app uses a warm, brownish wallet-inspired color scheme:

- **Deep Cocoa Brown**: `#4A2F24` - Primary color
- **Warm Mocha**: `#6B4A3A` - Secondary color
- **Cream White**: `#F7F2EE` - Background/Surface
- **Light Beige**: `#EFE6DF` - Main background
- **Muted Gold**: `#D6B98C` - Balance highlights
- **Soft Olive Green**: `#8FAF9A` - Income color
- **Dusty Rose**: `#C07A6A` - Expense color

## Dependencies 📦

- `firebase_core: ^3.6.0` - Firebase initialization
- `firebase_auth: ^5.3.1` - Authentication
- `google_sign_in: ^6.2.1` - Google Sign-In
- `google_fonts: ^6.2.1` - Poppins font
- `fl_chart: ^0.68.0` - Charts for analytics
- `intl: ^0.19.0` - Date and currency formatting

## Architecture 🏗️

- **Clean Architecture**: Separation of concerns with models, services, screens, and widgets
- **Service Layer**: Auth and Transaction services handle business logic
- **State Management**: Local state with setState (can be upgraded to Provider/Riverpod/Bloc)
- **Material 3**: Modern Material Design guidelines

## Features in Detail 🔍

### Authentication
- Secure Firebase Authentication
- Email validation
- Password strength requirements
- Error handling with user-friendly messages
- Auto-redirect based on auth state

### Transactions
- Add income/expense with category
- Date picker for transaction date
- Optional notes
- Real-time balance updates
- Transaction deletion with confirmation

### Analytics
- Daily transaction summary
- Weekly transaction overview
- Pie charts for income vs expense
- Bar charts for visualization
- Category-wise breakdown

## Troubleshooting 🔧

### Firebase Not Initializing
- **Android**: Ensure `google-services.json` is in `android/app/`
- **iOS**: Ensure `GoogleService-Info.plist` is in `ios/Runner/`
- Check that Firebase project is properly configured
- Verify package name (Android) or bundle ID (iOS) matches Firebase app configuration

### Google Sign-In Not Working
- **Android**: Verify SHA-1 fingerprint is added to Firebase
- **iOS**: Verify URL scheme is configured in Info.plist and matches REVERSED_CLIENT_ID
- Check OAuth consent screen configuration
- Ensure Google Sign-In is enabled in Firebase Console
- **iOS**: Run `pod install` in the `ios` directory

### Build Errors
- Run `flutter clean` and `flutter pub get`
- **iOS**: Run `cd ios && pod install && cd ..`
- Check that all dependencies are compatible
- **Android**: Verify Android SDK and build tools are up to date
- **iOS**: Verify Xcode version is 12+ and deployment target is iOS 12.0+

## Future Enhancements 🚀

- Cloud storage with Firestore for transaction sync
- Multiple account support
- Recurring transactions
- Budget planning and alerts
- Export transactions to CSV/PDF
- Dark mode support
- Biometric authentication
- Transaction search and filters

## License 📄

This project is created for educational purposes.

## Support 💬

For issues and questions, please check the code comments or refer to Flutter and Firebase documentation.

---

**Built with ❤️ using Flutter**
