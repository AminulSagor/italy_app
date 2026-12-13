import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/features/drawer_features/shop/models/shop_models.dart';

void main() {
  test('parses a yearly Ad-Free subscription and its store mapping', () {
    final StorePackageModel package = StorePackageModel.fromJson(
      <String, dynamic>{
        'id': 'package-id',
        'type': 'ad_free',
        'name': 'Ad-Free Yearly',
        'priceEur': '15.00',
        'billingModel': 'yearly',
        'storeProduct': <String, dynamic>{
          'id': 'mapping-id',
          'provider': 'google_play',
          'productId': 'ad_free',
          'productType': 'subscription',
          'basePlanId': 'yearly',
          'isActive': true,
        },
      },
    );

    expect(package.type, StorePackageType.adFree);
    expect(package.isSubscription, isTrue);
    expect(package.isYearly, isTrue);
    expect(package.storeProduct?.productId, 'ad_free');
    expect(package.storeProduct?.basePlanId, 'yearly');
    expect(package.entitlementSummary, '1 year without ads');
  });

  test('preserves Android coupon eligibility and discounted quote pricing', () {
    final StorePackageModel package = StorePackageModel.fromJson(
      <String, dynamic>{
        'id': 'coupon-package',
        'type': 'ai_bundle',
        'name': 'Coupon package',
        'couponEnabled': true,
      },
    );
    final StoreQuotePricingModel pricing = StoreQuotePricingModel.fromJson(
      <String, dynamic>{
        'selectedCurrency': 'EUR',
        'originalAmount': 10,
        'couponCode': 'SAVE20',
        'discountPercentage': 20,
        'discountAmount': 2,
        'payableAmount': 8,
      },
    );

    expect(package.couponEnabled, isTrue);
    expect(pricing.couponCode, 'SAVE20');
    expect(pricing.discountPercentage, 20);
    expect(pricing.discountAmount, 2);
    expect(pricing.payableAmount, 8);
  });

  test('serializes a coupon into a store order payload', () {
    const CreateStoreOrderPayloadModel payload = CreateStoreOrderPayloadModel(
      packageId: 'coupon-package',
      currency: RefillCurrency.eur,
      paymentProvider: 'google_play',
      productId: 'coupon-product',
      idempotencyKey: 'request-id',
      couponCode: 'SAVE20',
    );

    expect(payload.toJson()['couponCode'], 'SAVE20');
  });
}
