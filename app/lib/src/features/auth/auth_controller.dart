import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../subscription/subscription_controller.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthState>>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    ref,
  )..load();
});

class AuthController extends StateNotifier<AsyncValue<AuthState>> {
  AuthController(this._repo, this._ref) : super(const AsyncLoading());

  final AuthRepository _repo;
  final Ref _ref;

  Future<void> load() async {
    state = const AsyncLoading();
    final signedIn = await _repo.isSignedIn();
    if (!signedIn) {
      state = const AsyncData(AuthState.signedOut());
      return;
    }
    final identifier = await _repo.getIdentifier();
    if (identifier == null || identifier.trim().isEmpty) {
      state = const AsyncData(AuthState.signedOut());
      return;
    }
    // Re-fetch JWT if missing (e.g. user logged in before backend auth was added)
    await _repo.signInWithIdentifier(identifier.trim());
    state = AsyncData(AuthState.signedIn(identifier: identifier));
  }

  Future<void> signIn(String identifier) async {
    state = const AsyncLoading();
    await _repo.signInWithIdentifier(identifier.trim());
    state = AsyncData(AuthState.signedIn(identifier: identifier.trim()));
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    await _repo.signOut();
    await _ref.read(subscriptionControllerProvider.notifier).clearOnSignOut();
    state = const AsyncData(AuthState.signedOut());
  }
}

