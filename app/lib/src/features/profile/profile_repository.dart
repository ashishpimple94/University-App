import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api_client.dart';
import 'profile.dart';

class ProfileRepository {
  static const _kName    = 'profile.name';
  static const _kCity    = 'profile.city';
  static const _kCollege = 'profile.college';
  static const _kBatch   = 'profile.batch';

  Future<Profile> load() async {
    final prefs = await SharedPreferences.getInstance();
    return Profile(
      name:        prefs.getString(_kName)    ?? '',
      city:        prefs.getString(_kCity)    ?? '',
      collegeName: prefs.getString(_kCollege) ?? '',
      batch:       prefs.getString(_kBatch)   ?? '',
    );
  }

  Future<void> save(Profile profile) async {
    // 1. Save locally first — always works even offline
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName,    profile.name);
    await prefs.setString(_kCity,    profile.city);
    await prefs.setString(_kCollege, profile.collegeName);
    await prefs.setString(_kBatch,   profile.batch);

    // 2. Sync to backend — so admin Students page shows real info
    try {
      await ApiClient.patch(
        '/auth/me/profile',
        body: {
          'name':        profile.name,
          'city':        profile.city,
          'collegeName': profile.collegeName,
          'batch':       profile.batch,
        },
      );
    } catch (_) {
      // Backend unreachable — local save already done, ignore silently
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kName);
    await prefs.remove(_kCity);
    await prefs.remove(_kCollege);
    await prefs.remove(_kBatch);
  }
}
