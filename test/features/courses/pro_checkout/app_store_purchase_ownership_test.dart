import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/core/services/api_error_handler.dart';
import 'package:italir_pothe/features/courses/sub_features/pro_checkout/controllers/pro_checkout_controller.dart';
import 'package:italir_pothe/features/courses/sub_features/pro_checkout/models/pro_checkout_models.dart';

void main() {
  group('App Store course ownership errors', () {
    test('recognizes a signed transaction order-binding mismatch', () {
      final ApiResult<ProPurchaseResultModel>
      result = ApiResult<ProPurchaseResultModel>.failure(
        error: 'App Store appAccountToken does not match the backend order ID.',
        statusCode: 400,
      );

      expect(
        ProCheckoutController.isAppStoreOrderBindingMismatch(result),
        isTrue,
      );
    });

    test('recognizes the authoritative different-user conflict code', () {
      final ApiResult<ProPurchaseResultModel> result =
          ApiResult<ProPurchaseResultModel>.failure(
            error: 'The purchase belongs to another application user.',
            errorCode: 'APP_STORE_PURCHASE_LINKED_TO_ANOTHER_USER',
            statusCode: 409,
          );

      expect(
        ProCheckoutController.isAppStoreOrderBindingMismatch(result),
        isTrue,
      );
    });

    test('does not classify unrelated validation failures as ownership', () {
      final ApiResult<ProPurchaseResultModel> result =
          ApiResult<ProPurchaseResultModel>.failure(
            error: 'App Store product ID does not match the ordered product.',
            statusCode: 400,
          );

      expect(
        ProCheckoutController.isAppStoreOrderBindingMismatch(result),
        isFalse,
      );
    });
  });
}
