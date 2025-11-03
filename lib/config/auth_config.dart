// Google OAuth client IDs
// - On Android, use the Web (server) client ID to receive an idToken
// - On iOS, use the iOS client ID (not reversed)

// TODO: Replace these with your actual client IDs from Google Cloud Console
const String googleWebClientId = "YOUR_WEB_CLIENT_ID.apps.googleusercontent.com";
const String iosClientId = "YOUR_IOS_CLIENT_ID.apps.googleusercontent.com";

// Instructions:
// 1. Go to Google Cloud Console (https://console.cloud.google.com/)
// 2. Create OAuth 2.0 Client IDs for:
//    - Android: Package name = com.vbt.valuebuyin, Add your SHA-1 fingerprint
//    - Web: For Supabase integration
//    - iOS: Bundle ID = com.vbt.valuebuyin (if building for iOS)
// 3. Replace the placeholders above with your actual client IDs
// 4. For iOS, also update Info.plist with your reversed client ID


