import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'entitlement_repository.dart';

final entitlementRepositoryProvider = Provider<EntitlementRepository>((ref) {
  return EntitlementRepository();
});

final paidNotesUnlockedProvider =
    StateNotifierProvider<PaidNotesUnlockedController, AsyncValue<bool>>((ref) {
  return PaidNotesUnlockedController(ref.watch(entitlementRepositoryProvider))
    ..load();
});

class PaidNotesUnlockedController extends StateNotifier<AsyncValue<bool>> {
  PaidNotesUnlockedController(this._repo) : super(const AsyncLoading());

  final EntitlementRepository _repo;

  Future<void> load() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.isPaidNotesUnlocked());
  }

  Future<void> setUnlocked(bool value) async {
    state = const AsyncLoading();
    await _repo.setPaidNotesUnlocked(value);
    state = AsyncData(value);
  }
}

