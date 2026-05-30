import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'subscription_plan.dart';
import 'subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository();
});

final subscriptionControllerProvider =
    StateNotifierProvider<SubscriptionController, AsyncValue<SubscriptionState>>((ref) {
  return SubscriptionController(ref.watch(subscriptionRepositoryProvider))..load();
});

class SubscriptionState {
  const SubscriptionState({
    required this.plan,
    required this.hasChosenPlan,
  });

  /// Defaults to free until user picks a plan.
  final SubscriptionPlan plan;
  final bool hasChosenPlan;

  bool get isPro => plan.isPro;
  bool get isBasic => plan.isBasic;

  String get tierLabel => plan.title;

  String get statusText {
    if (!hasChosenPlan) return 'Choose a plan to continue';
    return plan.isPro ? 'Pro · ${plan.priceLabel}' : 'Basic · Free';
  }

  String get homeBadgeLabel {
    if (!hasChosenPlan) return 'Setup';
    return plan.isPro ? 'Pro' : 'Basic';
  }
}

class SubscriptionController extends StateNotifier<AsyncValue<SubscriptionState>> {
  SubscriptionController(this._repo) : super(const AsyncLoading());

  final SubscriptionRepository _repo;

  Future<void> load() async {
    state = const AsyncLoading();
    final chosen = await _repo.hasChosenPlan();
    final stored = await _repo.currentPlan();
    state = AsyncData(
      SubscriptionState(
        plan: stored ?? SubscriptionPlan.free,
        hasChosenPlan: chosen,
      ),
    );
  }

  Future<void> selectPlan(SubscriptionPlan plan) async {
    state = const AsyncLoading();
    await _repo.selectPlan(plan);
    await load();
  }

  Future<void> clearOnSignOut() async {
    state = const AsyncLoading();
    await _repo.clearOnSignOut();
    state = const AsyncData(
      SubscriptionState(plan: SubscriptionPlan.free, hasChosenPlan: false),
    );
  }
}
