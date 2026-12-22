import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/features/courses/sub_features/pro_checkout/models/pro_checkout_models.dart';
import 'package:italir_pothe/features/courses/sub_features/pro_checkout/services/course_store_price_formatter.dart';

void main() {
  test('preserves offer id in pending course purchase storage', () {
    final ProPendingGooglePlayPurchaseModel pending =
        ProPendingGooglePlayPurchaseModel.fromJson(<String, dynamic>{
          'appUserId': 'user',
          'courseId': 'course',
          'orderId': 'order',
          'orderNumber': 'IP-1',
          'productId': 'lifetime',
          'provider': 'app_store',
          'providerProductId': 'mapping',
          'offerType': 'offer_code',
          'offerId': 'WELCOME20',
          'createdAt': '2026-12-20T00:00:00Z',
        });

    expect(pending.offerId, 'WELCOME20');
    expect(pending.toJson()['offerId'], 'WELCOME20');
  });

  test('localizes coupon price using the App Store currency', () {
    expect(
      localizedCourseOfferPrice(
        storeRegularPrice: 8.99,
        quotedRegularPrice: '€8.99',
        quotedDiscountPrice: '€6.99',
        currencyCode: 'USD',
      ),
      r'$6.99',
    );
  });

  test('does not invent a localized discount for an invalid quote', () {
    expect(
      localizedCourseOfferPrice(
        storeRegularPrice: 8.99,
        quotedRegularPrice: '€6.99',
        quotedDiscountPrice: '€8.99',
        currencyCode: 'USD',
      ),
      isNull,
    );
  });
}
