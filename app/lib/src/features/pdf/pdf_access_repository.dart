import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pdfAccessRepositoryProvider = Provider<PdfAccessRepository>((ref) {
  return PdfAccessRepository();
});

/// Tracks first free PDF usage (demo). Premium needs subscription or legacy paid-notes flag.
class PdfAccessRepository {
  static const _kFreeUsed = 'pdf.free_slot_used';

  Future<bool> hasUsedFreePdf() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kFreeUsed) ?? false;
  }

  Future<void> markFreePdfUsed() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kFreeUsed, true);
  }

  Future<void> resetDemo() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kFreeUsed);
  }
}
