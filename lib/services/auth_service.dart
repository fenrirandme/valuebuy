import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:valuebuyin/config/auth_config.dart';

class AuthService extends GetxService {
  final logger = Logger();
  late Stream<AuthState> _authStateStream;

  @override
  void onInit() {
    super.onInit();
    _initializeAuthListener();
  }

  void _initializeAuthListener() {
    _authStateStream = Supabase.instance.client.auth.onAuthStateChange;
    _authStateStream.listen((data) {
      final event = data.event;
      final session = data.session;

      logger.d('Global auth event: $event, session: $session');

      if (event == AuthChangeEvent.signedOut) {
        logger.d('User signed out, navigating to login');
        Get.offAllNamed('/login');
      } else if (event == AuthChangeEvent.signedIn && session != null) {
        logger.d('User signed in, session established');
        // Navigation will be handled by individual login methods
      }
    });
  }

  Future<bool> isAuthenticated() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      final user = Supabase.instance.client.auth.currentUser;
      return session != null && user != null;
    } catch (e) {
      logger.e('Error checking authentication: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      logger.d('User signed out successfully');
    } catch (e) {
      logger.e('Error signing out: $e');
      rethrow;
    }
  }

  User? getCurrentUser() {
    return Supabase.instance.client.auth.currentUser;
  }

  Session? getCurrentSession() {
    return Supabase.instance.client.auth.currentSession;
  }

  Future<AuthResponse?> signInWithGoogle() async {
    try {
      logger.d('Starting Google Sign-In process');
      
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? iosClientId
            : googleWebClientId,
        scopes: const ['email', 'profile'],
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        logger.d('Google sign-in cancelled by user');
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Missing Google Auth Token');
      }

      logger.d('Google authentication successful, signing in with Supabase');

      final response = await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      if (response.user != null) {
        await storeUserData(response.user!);
        logger.d('Google Sign-In successful');
      }

      return response;
    } catch (e) {
      logger.e('Google Sign-In failed: $e');
      rethrow;
    }
  }

  Future<void> storeUserData(User user) async {
    try {
      String fullName = 'User';
      String email = '';
      String avatarUrl = '';
      String phone = '';

      if (user.appMetadata['provider'] == 'google') {
        fullName =
            user.userMetadata?['full_name'] ??
            user.userMetadata?['name'] ??
            user.userMetadata?['display_name'] ??
            'User';
        email = user.email ?? '';
        avatarUrl =
            user.userMetadata?['avatar_url'] ??
            user.userMetadata?['picture'] ??
            user.userMetadata?['photo_url'] ??
            '';
        phone = user.phone ?? '';
      } else {
        fullName = user.userMetadata?['full_name'] ?? 'User';
        email = user.email ?? '';
        avatarUrl = user.userMetadata?['avatar_url'] ?? '';
        phone = user.phone ?? '';
      }

      logger.d('Storing user data: $fullName, $email, $phone');

      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'email': email,
        'full_name': fullName,
        'avatar_url': avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      await Supabase.instance.client.from('users').upsert({
        'id': user.id,
        'user_name': fullName,
        'email': email,
        'phone_number': phone,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      logger.d('User data stored successfully in both tables');
    } catch (e) {
      logger.e('Error storing user data: $e');
      rethrow;
    }
  }
}
