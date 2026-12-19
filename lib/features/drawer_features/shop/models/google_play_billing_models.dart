import 'shop_models.dart';
import 'shop_order_models.dart';

class PendingGooglePlayPurchaseModel {
  const PendingGooglePlayPurchaseModel({
    required this.appUserId,
    required this.orderId,
    required this.packageId,
    required this.provider,
    required this.productId,
    required this.productType,
    required this.basePlanId,
    required this.offerId,
    required this.offerType,
    this.applePackageCoupon = false,
    required this.obfuscatedAccountId,
    required this.createdAt,
    this.appStorePromotionalOffer,
    this.verifiedCompletion,
    this.replacesProductId = '',
    this.preexistingPurchaseTokens = const <String>[],
  });

  final String appUserId;
  final String orderId;
  final String packageId;
  final String provider;
  final String productId;
  final StoreProviderProductType productType;
  final String basePlanId;
  final String offerId;
  final String offerType;
  final bool applePackageCoupon;
  final String obfuscatedAccountId;
  final DateTime createdAt;
  final AppStorePromotionalOfferModel? appStorePromotionalOffer;
  final StorePurchaseCompletionModel? verifiedCompletion;

  /// Google Play: product ID of the active subscription this purchase
  /// replaces (plan switch). Empty for a normal purchase.
  final String replacesProductId;

  /// Google Play: purchase tokens for this product that already existed when
  /// the order was created. They belong to earlier orders and must never be
  /// verified against this one (monthly and yearly share one product ID).
  final List<String> preexistingPurchaseTokens;

  factory PendingGooglePlayPurchaseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> completion = shopJsonMap(
      json['verifiedCompletion'],
    );

    return PendingGooglePlayPurchaseModel(
      appUserId: shopString(json['appUserId']),
      orderId: shopString(json['orderId']),
      packageId: shopString(json['packageId']),
      provider: shopString(json['provider'], fallback: 'google_play'),
      productId: shopString(json['productId']),
      productType: StoreProviderProductType.fromApi(
        shopString(json['productType']),
      ),
      basePlanId: shopString(json['basePlanId']),
      offerId: shopString(json['offerId']),
      offerType: shopString(json['offerType']),
      applePackageCoupon: json['applePackageCoupon'] == true,
      obfuscatedAccountId: shopString(
        json['obfuscatedAccountId'],
      ).trim().toLowerCase(),
      createdAt:
          DateTime.tryParse(shopString(json['createdAt']))?.toLocal() ??
          DateTime.now(),
      appStorePromotionalOffer:
          shopJsonMap(json['appStorePromotionalOffer']).isEmpty
          ? null
          : AppStorePromotionalOfferModel.fromJson(
              shopJsonMap(json['appStorePromotionalOffer']),
            ),
      verifiedCompletion: completion.isEmpty
          ? null
          : StorePurchaseCompletionModel.fromJson(completion),
      replacesProductId: shopString(json['replacesProductId']),
      preexistingPurchaseTokens: json['preexistingPurchaseTokens'] is List
          ? (json['preexistingPurchaseTokens'] as List)
                .map((dynamic item) => item.toString())
                .toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'appUserId': appUserId,
    'orderId': orderId,
    'packageId': packageId,
    'provider': provider,
    'productId': productId,
    'productType': productType.apiValue,
    'basePlanId': basePlanId,
    'offerId': offerId,
    'offerType': offerType,
    if (applePackageCoupon) 'applePackageCoupon': true,
    'obfuscatedAccountId': obfuscatedAccountId,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'appStorePromotionalOffer': appStorePromotionalOffer == null
        ? null
        : <String, dynamic>{
            'offerId': appStorePromotionalOffer!.offerId,
            'keyId': appStorePromotionalOffer!.keyId,
            'nonce': appStorePromotionalOffer!.nonce,
            'timestamp': appStorePromotionalOffer!.timestamp,
            'signature': appStorePromotionalOffer!.signature,
          },
    'verifiedCompletion': verifiedCompletion?.toJson(),
    'replacesProductId': replacesProductId,
    'preexistingPurchaseTokens': preexistingPurchaseTokens,
  };

  PendingGooglePlayPurchaseModel copyWith({
    String? appUserId,
    StorePurchaseCompletionModel? verifiedCompletion,
  }) {
    return PendingGooglePlayPurchaseModel(
      appUserId: appUserId ?? this.appUserId,
      orderId: orderId,
      packageId: packageId,
      provider: provider,
      productId: productId,
      productType: productType,
      basePlanId: basePlanId,
      offerId: offerId,
      offerType: offerType,
      applePackageCoupon: applePackageCoupon,
      obfuscatedAccountId: obfuscatedAccountId,
      createdAt: createdAt,
      appStorePromotionalOffer: appStorePromotionalOffer,
      verifiedCompletion: verifiedCompletion ?? this.verifiedCompletion,
      replacesProductId: replacesProductId,
      preexistingPurchaseTokens: preexistingPurchaseTokens,
    );
  }
}

enum GooglePlayPurchaseOutcomeStatus {
  completed,
  pending,
  cancelled,
  failed,
  accountConflict,
}

class GooglePlayPurchaseOutcome {
  const GooglePlayPurchaseOutcome({
    required this.status,
    required this.message,
    this.completion,
    this.accountHint = '',
    this.signInMethods = const <String>[],
  });

  final GooglePlayPurchaseOutcomeStatus status;
  final String message;
  final StorePurchaseCompletionModel? completion;
  final String accountHint;
  final List<String> signInMethods;
}
