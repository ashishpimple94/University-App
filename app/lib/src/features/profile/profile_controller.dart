import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile.dart';
import 'profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final profileControllerProvider =
    StateNotifierProvider<ProfileController, AsyncValue<Profile>>((ref) {
  return ProfileController(ref.watch(profileRepositoryProvider))..load();
});

class ProfileController extends StateNotifier<AsyncValue<Profile>> {
  ProfileController(this._repo) : super(const AsyncLoading());

  final ProfileRepository _repo;

  Future<void> load() async {
    state = const AsyncLoading();
    state = AsyncData(await _repo.load());
  }

  Future<void> save(Profile profile) async {
    state = const AsyncLoading();
    await _repo.save(profile);
    state = AsyncData(profile);
  }

  Future<void> clear() async {
    state = const AsyncLoading();
    await _repo.clear();
    state = const AsyncData(Profile(name: '', city: '', collegeName: '', batch: ''));
  }
}

