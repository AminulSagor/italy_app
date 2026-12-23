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

  test('uses only the StoreKit regular price before offer redemption', () {
    expect(localizedCourseOfferDisplayPrice(r'$8.99'), r'$8.99');
  });

  test('normalizes surrounding whitespace in the StoreKit price', () {
    expect(localizedCourseOfferDisplayPrice('  €8.99  '), '€8.99');
  });
}
