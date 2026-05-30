import 'package:shared_preferences/shared_preferences.dart';

class EntitlementRepository {
  static const _kPaidNotesUnlocked = 'entitlements.paid_notes_unlocked';

  Future<bool> isPaidNotesUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kPaidNotesUnlocked) ?? false;
  }

  Future<void> setPaidNotesUnlocked(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPaidNotesUnlocked, value);
  }
}

