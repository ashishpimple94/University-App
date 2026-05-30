import 'package:shared_preferences/shared_preferences.dart';

import 'subscription_plan.dart';

class SubscriptionRepository {
  static const _kPlan = 'subscription.plan';
  static const _kPlanChosen = 'subscription.plan_chosen';

  Future<SubscriptionPlan?> currentPlan() async {
    final p = await SharedPreferences.getInstance();
    return SubscriptionPlanX.fromStorage(p.getString(_kPlan));
  }

  Future<bool> hasChosenPlan() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kPlanChosen) ?? false;
  }

  /// User picked a plan on onboarding or subscription screen (demo).
  Future<void> selectPlan(SubscriptionPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPlan, plan.storageKey);
    await prefs.setBool(_kPlanChosen, true);
  }

  Future<void> clearOnSignOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPlan);
    await prefs.remove(_kPlanChosen);
  }
}
