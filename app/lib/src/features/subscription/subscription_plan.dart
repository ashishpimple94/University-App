/// App subscription tiers shown after login.
enum SubscriptionPlan {
  /// Basic — free content only (exams, demo tests, free PDFs).
  free,

  /// Pro — monthly billing (demo).
  monthly,

  /// Pro — yearly billing (demo).
  yearly,
}

extension SubscriptionPlanX on SubscriptionPlan {
  bool get isPro => this == SubscriptionPlan.monthly || this == SubscriptionPlan.yearly;

  bool get isBasic => this == SubscriptionPlan.free;

  String get storageKey {
    switch (this) {
      case SubscriptionPlan.free:
        return 'free';
      case SubscriptionPlan.monthly:
        return 'monthly';
      case SubscriptionPlan.yearly:
        return 'yearly';
    }
  }

  String get title {
    switch (this) {
      case SubscriptionPlan.free:
        return 'Basic (Free)';
      case SubscriptionPlan.monthly:
        return 'Pro Monthly';
      case SubscriptionPlan.yearly:
        return 'Pro Yearly';
    }
  }

  String get subtitle {
    switch (this) {
      case SubscriptionPlan.free:
        return 'Live exams, demo tests & free PDFs';
      case SubscriptionPlan.monthly:
        return 'Premium PDFs, videos & full access';
      case SubscriptionPlan.yearly:
        return 'Best value — all Pro features for a year';
    }
  }

  String get priceLabel {
    switch (this) {
      case SubscriptionPlan.free:
        return '₹0';
      case SubscriptionPlan.monthly:
        return '₹199 / mo';
      case SubscriptionPlan.yearly:
        return '₹1,999 / yr';
    }
  }

  static SubscriptionPlan? fromStorage(String? raw) {
    switch (raw) {
      case 'free':
        return SubscriptionPlan.free;
      case 'monthly':
        return SubscriptionPlan.monthly;
      case 'yearly':
        return SubscriptionPlan.yearly;
      default:
        return null;
    }
  }
}
