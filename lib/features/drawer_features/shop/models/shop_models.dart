enum StorePackageType {
  aiBundle('ai_bundle'),
  streakFreeze('streak_freeze'),
  cvCredit('cv_credit'),
  adFree('ad_free');

  const StorePackageType(this.apiValue);
  final String apiValue;
  static StorePackageType fromApi(String? value) {
    return StorePackageType.values.firstWhere(
      (StorePackageType type) => type.apiValue == value,
      orElse: () => StorePackageType.aiBundle,
    );
  }
}

enum RefillCurrency {
  eur('EUR', '€'),
  bdt('BDT', '৳');

  const RefillCurrency(this.apiValue, this.symbol);
  final String apiValue;
  final String symbol;
}

enum CheckoutPaymentMethod {
  googlePlay('google_play'),
  appStore('app_store');

  const CheckoutPaymentMethod(this.providerValue);
  final String providerValue;
  static CheckoutPaymentMethod fromProvider(String? value) {
    return CheckoutPaymentMethod.values.firstWhere(
      (CheckoutPaymentMethod method) => method.providerValue == value,
      orElse: () => CheckoutPaymentMethod.googlePlay,
    );
  }
}

enum StoreProviderProductType {
  consumable('consumable'),
  nonConsumable('non_consumable'),
  subscription('subscription');

  const StoreProviderProductType(this.apiValue);
  final String apiValue;
  static StoreProviderProductType fromApi(String? value) {
    return StoreProviderProductType.values.firstWhere(
      (StoreProviderProductType type) => type.apiValue == value,
      orElse: () => StoreProviderProductType.consumable,
    );
  }
}

class StoreProviderProductModel {
  const StoreProviderProductModel({
    required this.id,
    required this.provider,
    required this.productId,
    required this.productType,
    required this.basePlanId,
    required this.offerId,
    required this.isActive,
  });
  final String id;
  final String provider;
  final String productId;
  final StoreProviderProductType productType;
  final String basePlanId;
  final String offerId;
  final bool isActive;
  bool get isConsumable => productType == StoreProviderProductType.consumable;
  bool get isSubscription =>
      productType == StoreProviderProductType.subscription;
  factory StoreProviderProductModel.fromJson(Map<String, dynamic> json) {
    return StoreProviderProductModel(
      id: _string(json['id']),
      provider: _string(json['provider'], fallback: 'google_play'),
      productId: _string(json['productId']),
      productType: StoreProviderProductType.fromApi(
        _string(json['productType']),
      ),
      basePlanId: _string(json['basePlanId']),
      offerId: _string(json['offerId']),
      isActive: _bool(json['isActive']),
    );
  }
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'provider': provider,
    'productId': productId,
    'productType': productType.apiValue,
    'basePlanId': basePlanId.isEmpty ? null : basePlanId,
    'offerId': offerId.isEmpty ? null : offerId,
    'isActive': isActive,
  };
}

class StoreActiveSubscriptionModel {
  const StoreActiveSubscriptionModel({
    required this.id,
    required this.provider,
    required this.packageId,
    required this.productId,
    required this.basePlanId,
    required this.offerId,
    required this.status,
    required this.entitlementStatus,
    required this.autoRenewEnabled,
    required this.startedAt,
    required this.expiresAt,
    required this.canceledAt,
  });

  final String id;
  final String provider;
  final String packageId;
  final String productId;
  final String basePlanId;
  final String offerId;
  final String status;
  final String entitlementStatus;
  final bool autoRenewEnabled;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final DateTime? canceledAt;

  factory StoreActiveSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return StoreActiveSubscriptionModel(
      id: _string(json['id']),

      provider: _string(json['provider'], fallback: 'google_play'),

      packageId: _string(json['packageId']),

      productId: _string(json['productId']),

      basePlanId: _string(json['basePlanId']),

      offerId: _string(json['offerId']),

      status: _string(json['status']),

      entitlementStatus: _string(json['entitlementStatus']),

      autoRenewEnabled: _bool(json['autoRenewEnabled']),

      startedAt: _date(json['startedAt']),

      expiresAt: _date(json['expiresAt']),

      canceledAt: _date(json['canceledAt']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'provider': provider,
    'packageId': packageId,
    'productId': productId,

    'basePlanId': basePlanId.isEmpty ? null : basePlanId,

    'offerId': offerId.isEmpty ? null : offerId,

    'status': status,

    'entitlementStatus': entitlementStatus,

    'autoRenewEnabled': autoRenewEnabled,

    'startedAt': startedAt?.toIso8601String(),

    'expiresAt': expiresAt?.toIso8601String(),

    'canceledAt': canceledAt?.toIso8601String(),
  };
}

class StoreBalancesModel {
  const StoreBalancesModel({
    required this.aiVoiceMinutes,
    required this.aiVoiceSeconds,
    required this.aiTextTokens,
    required this.streakFreezeCount,
    required this.unlimitedProtectionActive,
    required this.unlimitedProtectionExpiresAt,
    required this.activeStreakSubscription,
    required this.cvCredits,
    required this.freeCvCreditsPerSignup,
    required this.freeCvGenerationsLimit,
    required this.freeCvGenerationsRemaining,
    required this.freeCvLimitExhausted,
    required this.totalCvGenerationsAvailable,
    required this.canCreateCv,
    required this.nextCvGenerationUses,
    required this.allowCvEditingWithoutCredit,
  });

  final int aiVoiceMinutes;

  final int aiVoiceSeconds;

  final int aiTextTokens;

  final int streakFreezeCount;

  final bool unlimitedProtectionActive;

  final DateTime? unlimitedProtectionExpiresAt;

  final StoreActiveSubscriptionModel? activeStreakSubscription;

  /// Purchased CV credits only.
  final int cvCredits;

  /// Admin-configured number of free CV creations.
  ///
  /// This existing field is preserved for compatibility
  /// with the old backend response.
  final int freeCvCreditsPerSignup;

  /// Total free CV creation limit configured by admin.
  final int freeCvGenerationsLimit;

  /// Number of free CV creations still available.
  final int freeCvGenerationsRemaining;

  /// True when the free CV allowance has reached zero.
  final bool freeCvLimitExhausted;

  /// Free generations plus purchased CV credits.
  final int totalCvGenerationsAvailable;

  /// Whether the user can currently create a new CV.
  final bool canCreateCv;

  /// Possible values:
  /// free, credit, none.
  final String nextCvGenerationUses;

  /// Whether edits and regenerations are free.
  final bool allowCvEditingWithoutCredit;

  bool get hasFreeCvGeneration => freeCvGenerationsRemaining > 0;

  bool get hasPurchasedCvCredit => cvCredits > 0;

  bool get nextCvUsesFreeAllowance => nextCvGenerationUses == 'free';

  bool get nextCvUsesPurchasedCredit => nextCvGenerationUses == 'credit';

  factory StoreBalancesModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> ai = _map(json['ai']);

    final Map<String, dynamic> streak = _map(json['streakFreeze']);

    final Map<String, dynamic> unlimited = _map(streak['unlimitedProtection']);

    final Map<String, dynamic> subscription = _map(unlimited['subscription']);

    final Map<String, dynamic> cv = _map(json['cv']);

    final int voiceSeconds = ai.containsKey('voiceSeconds')
        ? _int(ai['voiceSeconds'])
        : (_double(ai['voiceMinutes']) * 60).round();

    final int cvCredits = _int(cv['credits']);

    final int freeCreditsPerSignup = _int(
      cv['freeCreditsPerSignup'],
      fallback: 3,
    );

    /*
     * New backend field:
     * freeGenerationsLimit
     *
     * Old backend fallback:
     * freeCreditsPerSignup
     */
    final int freeGenerationsLimit = cv.containsKey('freeGenerationsLimit')
        ? _int(cv['freeGenerationsLimit'], fallback: freeCreditsPerSignup)
        : freeCreditsPerSignup;

    /*
     * New backend field:
     * freeGenerationsRemaining
     *
     * The fallback preserves compatibility with an
     * older backend that only returned the signup
     * free-credit configuration.
     */
    final int freeGenerationsRemaining =
        cv.containsKey('freeGenerationsRemaining')
        ? _int(cv['freeGenerationsRemaining'])
        : freeCreditsPerSignup;

    final bool freeLimitExhausted = cv.containsKey('freeLimitExhausted')
        ? _bool(cv['freeLimitExhausted'])
        : freeGenerationsRemaining <= 0;

    final int totalGenerationsAvailable =
        cv.containsKey('totalGenerationsAvailable')
        ? _int(cv['totalGenerationsAvailable'])
        : freeGenerationsRemaining + cvCredits;

    final bool canCreate = cv.containsKey('canCreate')
        ? _bool(cv['canCreate'])
        : totalGenerationsAvailable > 0;

    final String nextGenerationUses = _string(
      cv['nextGenerationUses'],
      fallback: freeGenerationsRemaining > 0
          ? 'free'
          : cvCredits > 0
          ? 'credit'
          : 'none',
    );

    return StoreBalancesModel(
      aiVoiceMinutes: voiceSeconds <= 0 ? 0 : (voiceSeconds / 60).ceil(),

      aiVoiceSeconds: voiceSeconds,

      aiTextTokens: _int(ai['textTokens']),

      streakFreezeCount: _int(streak['count']),

      unlimitedProtectionActive: _bool(unlimited['active']),

      unlimitedProtectionExpiresAt: _date(unlimited['expiresAt']),

      activeStreakSubscription: subscription.isEmpty
          ? null
          : StoreActiveSubscriptionModel.fromJson(subscription),

      cvCredits: cvCredits,

      freeCvCreditsPerSignup: freeCreditsPerSignup,

      freeCvGenerationsLimit: freeGenerationsLimit,

      freeCvGenerationsRemaining: freeGenerationsRemaining,

      freeCvLimitExhausted: freeLimitExhausted,

      totalCvGenerationsAvailable: totalGenerationsAvailable,

      canCreateCv: canCreate,

      nextCvGenerationUses: nextGenerationUses,

      allowCvEditingWithoutCredit: _bool(cv['allowEditingWithoutCredit']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ai': <String, dynamic>{
      'voiceMinutes': aiVoiceMinutes,

      'voiceSeconds': aiVoiceSeconds,

      'textTokens': aiTextTokens,
    },

    'streakFreeze': <String, dynamic>{
      'count': streakFreezeCount,

      'unlimitedProtection': <String, dynamic>{
        'active': unlimitedProtectionActive,

        'expiresAt': unlimitedProtectionExpiresAt?.toIso8601String(),

        'subscription': activeStreakSubscription?.toJson(),
      },
    },

    'cv': <String, dynamic>{
      /*
           * Purchased CV credits.
           */
      'credits': cvCredits,

      /*
           * Existing field preserved.
           */
      'freeCreditsPerSignup': freeCvCreditsPerSignup,

      /*
           * New free-generation fields.
           */
      'freeGenerationsLimit': freeCvGenerationsLimit,

      'freeGenerationsRemaining': freeCvGenerationsRemaining,

      'freeLimitExhausted': freeCvLimitExhausted,

      'totalGenerationsAvailable': totalCvGenerationsAvailable,

      'canCreate': canCreateCv,

      'nextGenerationUses': nextCvGenerationUses,

      'allowEditingWithoutCredit': allowCvEditingWithoutCredit,
    },
  };
}

class StorePackageModel {
  const StorePackageModel({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.priceEur,
    required this.billingModel,
    required this.marketingBadge,
    required this.aiVoiceMinutes,
    required this.aiTextTokens,
    required this.cvCredits,
    required this.streakFreezeCount,
    required this.streakProtectionMode,
    required this.protectionDurationDays,
    required this.couponEnabled,
    this.appleCouponEnabled = false,
    this.appleCouponOfferId = '',
    required this.sortOrder,
    this.aiVoiceSeconds = 0,
    this.storeProduct,
  });
  final String id;
  final StorePackageType type;
  final String name;
  final String description;
  final double priceEur;
  final String billingModel;
  final String marketingBadge;
  final int aiVoiceMinutes;
  final int aiVoiceSeconds;
  final int aiTextTokens;
  final int cvCredits;
  final int streakFreezeCount;
  final String streakProtectionMode;
  final int? protectionDurationDays;
  final bool couponEnabled;
  final bool appleCouponEnabled;
  final String appleCouponOfferId;
  final int sortOrder;
  final StoreProviderProductModel? storeProduct;

  bool get isMonthly => billingModel == 'monthly';
  bool get isYearly => billingModel == 'yearly';
  bool get isSubscription => isMonthly || isYearly;
  bool get isUnlimitedStreak => streakProtectionMode == 'monthly_unlimited';

  String get badgeLabel => marketingBadge == 'none' ? '' : marketingBadge;

  String get entitlementSummary {
    switch (type) {
      case StorePackageType.aiBundle:
        return '$aiVoiceMinutes Mins Voice | ${_compactNumber(aiTextTokens)} Tokens';
      case StorePackageType.streakFreeze:
        if (isUnlimitedStreak) {
          return '${protectionDurationDays ?? 30} days unlimited protection';
        }
        return '$streakFreezeCount Streak Freeze${streakFreezeCount == 1 ? '' : 's'}';
      case StorePackageType.cvCredit:
        return '$cvCredits CV Credit${cvCredits == 1 ? '' : 's'}';
      case StorePackageType.adFree:
        return isYearly ? '1 year without ads' : '1 month without ads';
    }
  }

  factory StorePackageModel.fromJson(Map<String, dynamic> json) {
    final int voiceMinutes = _int(json['aiVoiceMinutes']);
    final int voiceSeconds = json.containsKey('aiVoiceSeconds')
        ? _int(json['aiVoiceSeconds'])
        : voiceMinutes * 60;
    final Map<String, dynamic> product = _map(json['storeProduct']);

    return StorePackageModel(
      id: _string(json['id']),
      type: StorePackageType.fromApi(_string(json['type'])),
      name: _string(json['name'], fallback: 'Package'),
      description: _string(json['description']),
      priceEur: _double(json['priceEur']),
      billingModel: _string(json['billingModel'], fallback: 'one_time'),
      marketingBadge: _string(json['marketingBadge'], fallback: 'none'),
      aiVoiceMinutes: voiceMinutes,
      aiTextTokens: _int(json['aiTextTokens']),
      cvCredits: _int(json['cvCredits']),
      streakFreezeCount: _int(json['streakFreezeCount']),
      streakProtectionMode: _string(json['streakProtectionMode']),
      protectionDurationDays: _nullableInt(json['protectionDurationDays']),
      couponEnabled: _bool(json['couponEnabled']),
      appleCouponEnabled: _bool(json['appleCouponEnabled']),
      appleCouponOfferId: _string(json['appleCouponOfferId']),
      sortOrder: _int(json['sortOrder']),
      aiVoiceSeconds: voiceSeconds,
      storeProduct: product.isEmpty
          ? null
          : StoreProviderProductModel.fromJson(product),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'type': type.apiValue,
    'name': name,
    'description': description,
    'priceEur': priceEur.toStringAsFixed(2),
    'billingModel': billingModel,
    'marketingBadge': marketingBadge,
    'aiVoiceMinutes': aiVoiceMinutes,
    'aiVoiceSeconds': aiVoiceSeconds,
    'aiTextTokens': aiTextTokens,
    'cvCredits': cvCredits,
    'streakFreezeCount': streakFreezeCount,
    'streakProtectionMode': streakProtectionMode,
    'protectionDurationDays': protectionDurationDays,
    'couponEnabled': couponEnabled,
    'appleCouponEnabled': appleCouponEnabled,
    'appleCouponOfferId': appleCouponOfferId,
    'sortOrder': sortOrder,
    'storeProduct': storeProduct?.toJson(),
  };
}

class StoreShopSectionModel {
  const StoreShopSectionModel({
    required this.packageType,
    required this.title,
    required this.subtitle,
    required this.packageCount,
    required this.startingPriceEur,
  });

  final StorePackageType packageType;
  final String title;
  final String subtitle;
  final int packageCount;
  final double? startingPriceEur;

  factory StoreShopSectionModel.fromJson(Map<String, dynamic> json) {
    return StoreShopSectionModel(
      packageType: StorePackageType.fromApi(_string(json['packageType'])),
      title: _string(json['title']),
      subtitle: _string(json['subtitle']),
      packageCount: _int(json['packageCount']),
      startingPriceEur: _nullableDouble(json['startingPriceEur']),
    );
  }
}

class StoreShopModel {
  const StoreShopModel({
    required this.balances,
    required this.sections,
    required this.hasOrders,
    required this.latestOrderNumber,
  });

  final StoreBalancesModel balances;
  final List<StoreShopSectionModel> sections;
  final bool hasOrders;
  final String latestOrderNumber;

  factory StoreShopModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> history = _map(json['orderHistory']);
    return StoreShopModel(
      balances: StoreBalancesModel.fromJson(_map(json['balances'])),
      sections: _list(
        json['sections'],
      ).map(StoreShopSectionModel.fromJson).toList(growable: false),
      hasOrders: _bool(history['hasOrders']),
      latestOrderNumber: _string(history['latestOrderNumber']),
    );
  }
}

class AppStorePromotionalOfferModel {
  const AppStorePromotionalOfferModel({
    required this.offerId,
    required this.keyId,
    required this.nonce,
    required this.timestamp,
    required this.signature,
  });

  final String offerId;
  final String keyId;
  final String nonce;
  final int timestamp;
  final String signature;

  bool get isComplete =>
      offerId.isNotEmpty &&
      keyId.isNotEmpty &&
      nonce.isNotEmpty &&
      timestamp > 0 &&
      signature.isNotEmpty;

  factory AppStorePromotionalOfferModel.fromJson(Map<String, dynamic> json) {
    return AppStorePromotionalOfferModel(
      offerId: _string(json['offerId']),
      keyId: _string(json['keyId']),
      nonce: _string(json['nonce']),
      timestamp: _int(json['timestamp']),
      signature: _string(json['signature']),
    );
  }
}

class StoreProviderOptionModel {
  const StoreProviderOptionModel({
    required this.provider,
    required this.enabled,
    required this.productId,
    required this.productType,
    required this.basePlanId,
    required this.offerId,
    this.offerType = '',
    required this.developmentVerification,
    this.promotionalOffer,
    this.label = 'Google Play',
    this.unavailableReason = '',
  });

  final String provider;
  final bool enabled;
  final String productId;
  final StoreProviderProductType productType;
  final String basePlanId;
  final String offerId;
  final String offerType;
  final bool developmentVerification;
  final AppStorePromotionalOfferModel? promotionalOffer;
  final String label;
  final String unavailableReason;

  CheckoutPaymentMethod get method =>
      CheckoutPaymentMethod.fromProvider(provider);

  factory StoreProviderOptionModel.fromJson(Map<String, dynamic> json) {
    return StoreProviderOptionModel(
      provider: _string(json['provider'], fallback: 'google_play'),
      enabled: json.containsKey('enabled') ? _bool(json['enabled']) : true,
      productId: _string(json['productId']),
      productType: StoreProviderProductType.fromApi(
        _string(json['productType']),
      ),
      basePlanId: _string(json['basePlanId']),
      offerId: _string(json['offerId']),
      offerType: _string(json['offerType']),
      developmentVerification: _bool(json['developmentVerification']),
      promotionalOffer: _map(json['promotionalOffer']).isEmpty
          ? null
          : AppStorePromotionalOfferModel.fromJson(
              _map(json['promotionalOffer']),
            ),
      label: _string(
        json['label'],
        fallback: _string(json['provider']) == 'app_store'
            ? 'App Store'
            : 'Google Play',
      ),
      unavailableReason: _string(json['unavailableReason']),
    );
  }
}

class StoreQuotePricingModel {
  const StoreQuotePricingModel({
    required this.selectedCurrency,
    required this.originalAmount,
    required this.couponCode,
    required this.discountPercentage,
    required this.discountAmount,
    required this.payableAmount,
  });

  final String selectedCurrency;
  final double originalAmount;
  final String couponCode;
  final int discountPercentage;
  final double discountAmount;
  final double payableAmount;

  factory StoreQuotePricingModel.fromJson(Map<String, dynamic> json) {
    return StoreQuotePricingModel(
      selectedCurrency: _string(json['selectedCurrency'], fallback: 'EUR'),
      originalAmount: _double(json['originalAmount']),
      couponCode: _string(json['couponCode']),
      discountPercentage: _int(json['discountPercentage']),
      discountAmount: _double(json['discountAmount']),
      payableAmount: _double(json['payableAmount']),
    );
  }
}

/// How an Ad-Free checkout relates to the user's current Ad-Free plan.
/// mode: new | already_subscribed | upgrade | downgrade | managed_elsewhere
/// Upgrade (monthly -> yearly) is an in-app plan replacement. Downgrade
/// (yearly -> monthly) is blocked so the paid year is not cut short.
class AdFreeSubscriptionChangeModel {
  const AdFreeSubscriptionChangeModel({
    required this.mode,
    required this.currentPackageId,
    required this.currentProvider,
    required this.currentProductId,
    required this.currentBasePlanId,
    required this.currentExpiresAt,
  });

  final String mode;
  final String currentPackageId;
  final String currentProvider;
  final String currentProductId;
  final String currentBasePlanId;
  final DateTime? currentExpiresAt;

  bool get isAlreadySubscribed => mode == 'already_subscribed';
  bool get isUpgrade => mode == 'upgrade';
  bool get isDowngrade => mode == 'downgrade';
  bool get isManagedElsewhere => mode == 'managed_elsewhere';
  bool get blocksPurchase =>
      isAlreadySubscribed || isDowngrade || isManagedElsewhere;

  /// Blocked cases where the store's subscription page is the next step.
  bool get offersManageSubscription => isAlreadySubscribed || isDowngrade;

  factory AdFreeSubscriptionChangeModel.fromJson(Map<String, dynamic> json) {
    return AdFreeSubscriptionChangeModel(
      mode: _string(json['mode'], fallback: 'new'),
      currentPackageId: _string(json['currentPackageId']),
      currentProvider: _string(json['currentProvider']),
      currentProductId: _string(json['currentProductId']),
      currentBasePlanId: _string(json['currentBasePlanId']),
      currentExpiresAt: DateTime.tryParse(
        _string(json['currentExpiresAt']),
      )?.toLocal(),
    );
  }
}

class StoreQuoteResponseModel {
  const StoreQuoteResponseModel({
    required this.package,
    required this.pricing,
    required this.balances,
    required this.storeProduct,
    required this.supportedProviders,
    this.subscriptionChange,
  });

  final StorePackageModel package;
  final StoreQuotePricingModel pricing;
  final StoreBalancesModel balances;
  final StoreProviderProductModel storeProduct;
  final List<StoreProviderOptionModel> supportedProviders;

  /// Present only for Ad-Free subscriptions.
  final AdFreeSubscriptionChangeModel? subscriptionChange;

  factory StoreQuoteResponseModel.fromJson(Map<String, dynamic> json) {
    final StorePackageModel package = StorePackageModel.fromJson(
      _map(json['package']),
    );
    final Map<String, dynamic> productJson = _map(json['storeProduct']);
    final StoreProviderProductModel product = productJson.isEmpty
        ? package.storeProduct ?? _emptyProviderProduct()
        : StoreProviderProductModel.fromJson(productJson);
    final Map<String, dynamic> payment = _map(json['payment']);
    final String provider = _string(
      payment['provider'],
      fallback: product.provider,
    );
    final bool enabled = product.productId.isNotEmpty && product.isActive;

    return StoreQuoteResponseModel(
      package: package,
      pricing: StoreQuotePricingModel.fromJson(_map(json['pricing'])),
      balances: StoreBalancesModel.fromJson(_map(json['balances'])),
      storeProduct: product,
      subscriptionChange: json['subscriptionChange'] is Map
          ? AdFreeSubscriptionChangeModel.fromJson(
              _map(json['subscriptionChange']),
            )
          : null,
      supportedProviders: <StoreProviderOptionModel>[
        StoreProviderOptionModel(
          provider: provider,
          enabled: enabled,
          productId: product.productId,
          productType: product.productType,
          basePlanId: product.basePlanId,
          offerId: product.offerId,
          developmentVerification: _bool(payment['developmentVerification']),
          label: provider == 'app_store' ? 'App Store' : 'Google Play',
          unavailableReason: enabled
              ? ''
              : 'This package is not configured for this platform.',
        ),
      ],
    );
  }
}

class StorePackageListResponseModel {
  const StorePackageListResponseModel({
    required this.balances,
    required this.items,
    required this.page,
    required this.totalPages,
  });

  final StoreBalancesModel balances;
  final List<StorePackageModel> items;
  final int page;
  final int totalPages;

  factory StorePackageListResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> meta = _map(json['meta']);
    return StorePackageListResponseModel(
      balances: StoreBalancesModel.fromJson(_map(json['balances'])),
      items: _list(
        json['items'],
      ).map(StorePackageModel.fromJson).toList(growable: false),
      page: _int(meta['page'], fallback: 1),
      totalPages: _int(meta['totalPages'], fallback: 1),
    );
  }
}

class CreateStoreOrderPayloadModel {
  const CreateStoreOrderPayloadModel({
    required this.packageId,
    required this.currency,
    required this.paymentProvider,
    required this.productId,
    required this.idempotencyKey,
    this.couponCode = '',
  });

  final String packageId;
  final RefillCurrency currency;
  final String paymentProvider;
  final String productId;
  final String idempotencyKey;
  final String couponCode;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'packageId': packageId,
    'currency': currency.apiValue,
    'paymentProvider': paymentProvider,
    'productId': productId,
    'idempotencyKey': idempotencyKey,
    if (couponCode.trim().isNotEmpty)
      (paymentProvider == 'app_store' ? 'appleCouponCode' : 'couponCode'):
          couponCode.trim(),
  };
}

class VerifyGooglePlayPurchasePayloadModel {
  const VerifyGooglePlayPurchasePayloadModel({
    required this.productId,
    required this.purchaseToken,
    required this.transactionId,
  });

  final String productId;
  final String purchaseToken;
  final String transactionId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'productId': productId,
    'purchaseToken': purchaseToken,
    if (transactionId.isNotEmpty) 'transactionId': transactionId,
  };
}

class VerifyAppStorePurchasePayloadModel {
  const VerifyAppStorePurchasePayloadModel({
    required this.productId,
    required this.transactionId,
    required this.signedTransactionInfo,
  });

  final String productId;
  final String transactionId;
  final String signedTransactionInfo;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'productId': productId,
    'transactionId': transactionId,
    'signedTransactionInfo': signedTransactionInfo,
  };
}

class RestoreAppStoreSubscriptionPayloadModel
    extends VerifyAppStorePurchasePayloadModel {
  const RestoreAppStoreSubscriptionPayloadModel({
    required super.productId,
    required super.transactionId,
    required super.signedTransactionInfo,
    this.pendingOrderId = '',
  });

  final String pendingOrderId;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
    ...super.toJson(),
    if (pendingOrderId.isNotEmpty) 'pendingOrderId': pendingOrderId,
  };
}

Map<String, dynamic> shopJsonMap(dynamic value) => _map(value);
List<Map<String, dynamic>> shopJsonList(dynamic value) => _list(value);
String shopString(dynamic value, {String fallback = ''}) =>
    _string(value, fallback: fallback);
int shopInt(dynamic value, {int fallback = 0}) =>
    _int(value, fallback: fallback);
double shopDouble(dynamic value, {double fallback = 0}) =>
    _double(value, fallback: fallback);
bool shopBool(dynamic value) => _bool(value);
DateTime? shopDate(dynamic value) => _date(value);

StoreProviderProductModel _emptyProviderProduct() {
  return const StoreProviderProductModel(
    id: '',
    provider: 'google_play',
    productId: '',
    productType: StoreProviderProductType.consumable,
    basePlanId: '',
    offerId: '',
    isActive: false,
  );
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _list(dynamic value) {
  if (value is! List) return <Map<String, dynamic>>[];
  return value.map(_map).toList(growable: false);
}

String _string(dynamic value, {String fallback = ''}) {
  final String result = value?.toString().trim() ?? '';
  return result.isEmpty ? fallback : result;
}

int _int(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

int? _nullableInt(dynamic value) {
  if (value == null) return null;
  return _int(value);
}

double _double(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _nullableDouble(dynamic value) {
  if (value == null || value.toString().trim().isEmpty) return null;
  return _double(value);
}

bool _bool(dynamic value) {
  if (value is bool) return value;
  return value?.toString().toLowerCase() == 'true';
}

DateTime? _date(dynamic value) {
  final String raw = _string(value);
  return raw.isEmpty ? null : DateTime.tryParse(raw)?.toLocal();
}

String _compactNumber(int value) {
  if (value < 1000) return value.toString();
  if (value % 1000 == 0) return '${value ~/ 1000}k';
  return '${(value / 1000).toStringAsFixed(1)}k';
}
