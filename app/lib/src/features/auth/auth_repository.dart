import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api_client.dart';

class AuthRepository {
  static const _kSignedIn = 'auth.signed_in';
  static const _kIdentifier = 'auth.identifier';

  Future<bool> isSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kSignedIn) ?? false;
  }

  Future<String?> getIdentifier() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kIdentifier);
  }

  /// Login via backend API. Falls back to local-only sign-in if backend
  /// is unreachable (so the demo still works offline).
  Future<void> signInWithIdentifier(String identifier) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final data = await ApiClient.post(
        '/auth/student/login',
        body: {'identifier': identifier},
      );
      final token = data['token'] as String?;
      if (token != null) {
        await ApiClient.saveToken(token);
      }
    } catch (_) {
      // Backend unreachable — continue as demo/offline mode
    }

    await prefs.setBool(_kSignedIn, true);
    await prefs.setString(_kIdentifier, identifier);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSignedIn, false);
    await prefs.remove(_kIdentifier);
    await ApiClient.clearToken();
  }
}
