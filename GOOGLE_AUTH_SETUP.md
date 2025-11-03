# Google Authentication Setup Guide

## 🔧 Quick Setup Steps

### 1. Get SHA-1 Fingerprint (Android)
```bash
# Debug keystore (development)
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# Release keystore (production)
keytool -list -v -keystore path/to/your/release.keystore -alias your-key-alias
```

### 2. Google Cloud Console Setup
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create/Select your project
3. Enable Google+ API
4. Create OAuth 2.0 Client IDs:

#### Android Client:
- **Type**: Android
- **Package name**: `com.vbt.valuebuyin`
- **SHA-1**: [Your SHA-1 from step 1]

#### Web Client:
- **Type**: Web application
- **Name**: ValueBuyIn Web
- **Authorized redirect URIs**: `https://xfgrxmbysmngnwkzipkq.supabase.co/auth/v1/callback`

#### iOS Client (if building for iOS):
- **Type**: iOS
- **Bundle ID**: `com.vbt.valuebuyin`

### 3. Update Configuration Files

#### Replace in `lib/config/auth_config.dart`:
```dart
const String googleWebClientId = "YOUR_ACTUAL_WEB_CLIENT_ID.apps.googleusercontent.com";
const String iosClientId = "YOUR_ACTUAL_IOS_CLIENT_ID.apps.googleusercontent.com";
```

#### Update `ios/Runner/Info.plist`:
Replace `YOUR_REVERSED_CLIENT_ID` with your actual reversed client ID (format: `com.googleusercontent.apps.YOUR_CLIENT_ID`)

### 4. Supabase Configuration
1. Go to Supabase Dashboard → Authentication → Providers
2. Enable Google Provider
3. Add credentials:
   - **Client ID**: Your Web client ID
   - **Client Secret**: Your Web client secret

### 5. Test the Setup
```bash
flutter clean
flutter pub get
flutter run
```

## 🚨 Important Notes

- **Android**: Use Web client ID for idToken generation
- **iOS**: Use iOS client ID (not reversed)
- **Info.plist**: Use reversed client ID for URL schemes
- **SHA-1**: Must match exactly in Google Cloud Console
- **Package name**: Must match `com.vbt.valuebuyin` everywhere

## 🔍 Troubleshooting

### Common Issues:
1. **"Sign in failed"**: Check SHA-1 fingerprint matches
2. **"Invalid client"**: Verify client IDs are correct
3. **"Network error"**: Check internet connection and Google services
4. **iOS not working**: Verify Info.plist has correct reversed client ID

### Debug Commands:
```bash
# Check SHA-1 fingerprint
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey

# Clean and rebuild
flutter clean && flutter pub get && flutter run
```

