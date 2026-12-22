import 'dart:io';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/controllers/user_session_controller.dart';
import '../../../../../core/services/api_client.dart';
import '../models/pro_checkout_models.dart';
import 'package:get/get.dart' hide Response;

class ProCheckoutApiService {
  ProCheckoutApiService({
    required ApiClient apiClient,
    required UserSessionController userSessionController,
  }) : _apiClient = apiClient,
       _userSessionController = userSessionController;

  static const Uuid _uuid = Uuid();
  final ApiClient _apiClient;
  final UserSessionController _userSessionController;

  Future<ProOrderModel> fetchOrderSummary({
    required String courseId,
    required String fallbackCourseName,
    required int lessonCount,
    String providerProductId = '',
    String couponCode = '',
  }) async {
    final List<Response<dynamic>> responses =
        await Future.wait(<Future<Response<dynamic>>>[
          _fetchQuote(
            courseId,
            'EUR',
            providerProductId: providerProductId,
            couponCode: couponCode,
          ),
          _fetchQuote(
            courseId,
            'BDT',
            providerProductId: providerProductId,
            couponCode: couponCode,
          ),
        ]);

    final Map<String, dynamic> eur = _responseMap(responses[0]);
    final Map<String, dynamic> bdt = _responseMap(responses[1]);
    final Map<String, dynamic> course = proJsonMap(eur['course']);
    final Map<String, dynamic> product = proJsonMap(eur['storeProduct']);
    final List<dynamic> rawOptions = eur['purchaseOptions'] is List
        ? eur['purchaseOptions'] as List<dynamic>
        : const <dynamic>[];
    final List<ProStoreProductModel> purchaseOptions = rawOptions
        .whereType<Map>()
        .map(
          (Map<dynamic, dynamic> item) =>
              ProStoreProductModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
    final String courseName = _stringValue(course['title']).isEmpty
        ? fallbackCourseName
        : _stringValue(course['title']);
    if (product.isEmpty || _stringValue(product['productId']).isEmpty) {
      throw DioException(
        requestOptions: responses[0].requestOptions,
        message: 'No purchase option is configured for this platform.',
      );
    }

    return ProOrderModel(
      courseId: courseId,
      courseName: courseName,
      lessonCount: lessonCount,
      appName: 'gen_italir_pothe'.tr,
      headline: 'unlock_course_name'.trParams(<String, String>{
        'course': courseName,
      }),
      description: 'full_access_course_lessons'.trParams(<String, String>{
        'count': lessonCount.toString(),
        'course': courseName,
      }),
      trustedLabel: 'secure_course_purchase'.tr,
      plan: ProPlanModel(
        title: courseName,
        subtitle: 'lessons_course_access'.trParams(<String, String>{
          'count': lessonCount.toString(),
        }),
        eurPrice: _formatPrice(
          ProCurrency.eur,
          _stringValue(eur['payableAmount']),
        ),
        eurOldPrice: _formatPrice(
          ProCurrency.eur,
          _stringValue(eur['originalAmount']),
        ),
        bdtPrice: _formatPrice(
          ProCurrency.bdt,
          _stringValue(bdt['payableAmount']),
        ),
        bdtOldPrice: _formatPrice(
          ProCurrency.bdt,
          _stringValue(bdt['originalAmount']),
        ),
        discountLabel: 'course_price'.tr,
      ),
      features: <ProFeatureModel>[
        ProFeatureModel(
          title: 'all_lessons_count'.trParams(<String, String>{
            'count': lessonCount.toString(),
          }),
          iconName: 'school',
          tone: 'green',
        ),
        ProFeatureModel(
          title: 'course_resources'.tr,
          iconName: 'description',
          tone: 'blue',
        ),
        ProFeatureModel(
          title: 'progress_tracking'.tr,
          iconName: 'smart_toy',
          tone: 'orange',
        ),
        ProFeatureModel(
          title: 'final_exam_certificate'.tr,
          iconName: 'workspace_premium',
          tone: 'purple',
        ),
      ],
      storeProduct: ProStoreProductModel.fromJson(product),
      selectedProviderProductId: _stringValue(
        eur['selectedProviderProductId'],
        fallback: _stringValue(product['id']),
      ),
      purchaseOptions: purchaseOptions.isEmpty
          ? <ProStoreProductModel>[ProStoreProductModel.fromJson(product)]
          : purchaseOptions,
      couponCode: _stringValue(eur['couponCode']).toUpperCase(),
    );
  }

  Future<ProPendingGooglePlayPurchaseModel> createStoreOrder({
    required ProOrderModel order,
    required ProCurrency currency,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.post(
      '/course-commerce/orders',
      data: <String, dynamic>{
        'courseId': order.courseId,
        'paymentProvider': order.storeProduct.provider,
        'productId': order.storeProduct.productId,
        'providerProductId': order.selectedProviderProductId,
        'currency': currency == ProCurrency.bdt ? 'BDT' : 'EUR',
        'idempotencyKey': _uuid.v4(),
        if (order.couponCode.isNotEmpty) 'couponCode': order.couponCode,
      },
    );

    final Map<String, dynamic> body = _responseMap(response);

    final String orderId = _stringValue(body['id']);

    if (orderId.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Course purchase order ID is missing.',
      );
    }

    final String obfuscatedAccountId = _stringValue(
      body['googlePlayObfuscatedAccountId'],
    ).toLowerCase();

    if (Platform.isAndroid && obfuscatedAccountId.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Google Play account binding information is missing.',
      );
    }

    final String appUserId = _userSessionController.user.value?.id.trim() ?? '';

    if (appUserId.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'The current application user ID is unavailable.',
      );
    }

    return ProPendingGooglePlayPurchaseModel(
      appUserId: appUserId,
      courseId: order.courseId,
      orderId: orderId,
      orderNumber: _stringValue(body['orderNumber'], fallback: orderId),
      productId: order.storeProduct.productId,
      provider: order.storeProduct.provider,
      providerProductId: order.selectedProviderProductId,
      offerType: order.storeProduct.offerType,
      offerId: order.storeProduct.offerId,
      obfuscatedAccountId: obfuscatedAccountId,
      createdAt: DateTime.now(),
    );
  }

  Future<ProPurchaseResultModel> verifyGooglePlayPurchase({
    required ProPendingGooglePlayPurchaseModel pending,
    required String purchaseToken,
    required String transactionId,
    required String courseName,
    required int lessonCount,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.post(
      '/course-commerce/orders/${pending.orderId}/google-play/verify',
      data: <String, dynamic>{
        'productId': pending.productId,
        'purchaseToken': purchaseToken,
        if (transactionId.isNotEmpty) 'transactionId': transactionId,
      },
    );
    final Map<String, dynamic> body = _responseMap(response);
    final Map<String, dynamic> order = proJsonMap(body['order']);
    return _purchaseResult(
      order: order,
      fallbackOrderNumber: pending.orderNumber,
      courseName: courseName,
      lessonCount: lessonCount,
    );
  }

  Future<ProPurchaseResultModel> verifyAppStorePurchase({
    required ProPendingGooglePlayPurchaseModel pending,
    required String signedTransactionInfo,
    required String transactionId,
    required String courseName,
    required int lessonCount,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.post(
      '/course-commerce/orders/${pending.orderId}/app-store/verify',
      data: <String, dynamic>{
        'productId': pending.productId,
        'transactionId': transactionId,
        'signedTransactionInfo': signedTransactionInfo,
      },
    );
    final Map<String, dynamic> body = _responseMap(response);
    return _purchaseResult(
      order: proJsonMap(body['order']),
      fallbackOrderNumber: pending.orderNumber,
      courseName: courseName,
      lessonCount: lessonCount,
    );
  }

  Future<ProPurchaseResultModel> redeemAppStoreOfferCode({
    required ProPendingGooglePlayPurchaseModel pending,
    required String signedTransactionInfo,
    required String transactionId,
    required String courseName,
    required int lessonCount,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.post(
      '/course-commerce/app-store/offer-code/redeem',
      data: <String, dynamic>{
        'productId': pending.productId,
        'transactionId': transactionId,
        'signedTransactionInfo': signedTransactionInfo,
        if (pending.offerId.isNotEmpty) 'pendingOrderId': pending.orderId,
      },
    );
    final Map<String, dynamic> body = _responseMap(response);
    return _purchaseResult(
      order: proJsonMap(body['order']),
      fallbackOrderNumber: pending.orderNumber,
      courseName: courseName,
      lessonCount: lessonCount,
    );
  }

  Future<ProPurchaseResultModel> restoreAppStorePurchase({
    required String productId,
    required String signedTransactionInfo,
    required String transactionId,
    required String courseName,
    required int lessonCount,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.post(
      '/course-commerce/app-store/restore',
      data: <String, dynamic>{
        'productId': productId,
        'transactionId': transactionId,
        'signedTransactionInfo': signedTransactionInfo,
      },
    );
    final Map<String, dynamic> body = _responseMap(response);
    final Map<String, dynamic> restoredOrder = proJsonMap(body['order']);
    return _purchaseResult(
      order: restoredOrder,
      fallbackOrderNumber: _stringValue(
        restoredOrder['orderNumber'],
        fallback: _stringValue(restoredOrder['id']),
      ),
      courseName: courseName,
      lessonCount: lessonCount,
    );
  }

  Future<void> verifyGooglePlayPurchaseForRecovery({
    required ProPendingGooglePlayPurchaseModel pending,
    required String purchaseToken,
    required String transactionId,
  }) async {
    await _apiClient.dio.post(
      '/course-commerce/orders/${pending.orderId}/google-play/verify',
      data: <String, dynamic>{
        'productId': pending.productId,
        'purchaseToken': purchaseToken,
        if (transactionId.trim().isNotEmpty)
          'transactionId': transactionId.trim(),
      },
    );
  }

  Future<void> verifyAppStorePurchaseForRecovery({
    required ProPendingGooglePlayPurchaseModel pending,
    required String signedTransactionInfo,
    required String transactionId,
  }) async {
    await _apiClient.dio.post(
      '/course-commerce/orders/${pending.orderId}/app-store/verify',
      data: <String, dynamic>{
        'productId': pending.productId,
        'transactionId': transactionId,
        'signedTransactionInfo': signedTransactionInfo,
      },
    );
  }

  Future<void> redeemAppStoreOfferCodeForRecovery({
    required String productId,
    required String signedTransactionInfo,
    required String transactionId,
    String pendingOrderId = '',
  }) async {
    await _apiClient.dio.post(
      '/course-commerce/app-store/offer-code/redeem',
      data: <String, dynamic>{
        'productId': productId,
        'transactionId': transactionId,
        'signedTransactionInfo': signedTransactionInfo,
        if (pendingOrderId.trim().isNotEmpty)
          'pendingOrderId': pendingOrderId.trim(),
      },
    );
  }

  Future<bool> canAccessPendingOrder({
    required ProPendingGooglePlayPurchaseModel pending,
  }) async {
    await _apiClient.dio.get('/course-commerce/orders/${pending.orderId}');

    return true;
  }

  Future<String> pendingOrderStatus(String orderId) async {
    final Response<dynamic> response = await _apiClient.dio.get(
      '/course-commerce/orders/$orderId',
    );
    return _stringValue(_responseMap(response)['status']).toLowerCase();
  }

  Future<ProPurchaseResultModel?> recoverCompletedOrder({
    required ProPendingGooglePlayPurchaseModel pending,
    required String courseName,
    required int lessonCount,
  }) async {
    final Response<dynamic> response = await _apiClient.dio.get(
      '/course-commerce/orders/${pending.orderId}',
    );
    final Map<String, dynamic> order = _responseMap(response);
    final String status = _stringValue(order['status']).toLowerCase();
    if (status != 'paid' && status != 'completed') return null;
    return _purchaseResult(
      order: order,
      fallbackOrderNumber: pending.orderNumber,
      courseName: courseName,
      lessonCount: lessonCount,
    );
  }

  Future<Response<dynamic>> _fetchQuote(
    String courseId,
    String currency, {
    String providerProductId = '',
    String couponCode = '',
  }) {
    if (!Platform.isAndroid && !Platform.isIOS) {
      throw UnsupportedError('Store course purchases require Android or iOS.');
    }
    return _apiClient.dio.get(
      '/course-purchases/courses/$courseId/quote',
      queryParameters: <String, dynamic>{
        'currency': currency,
        'provider': Platform.isAndroid ? 'google_play' : 'app_store',
        if (providerProductId.trim().isNotEmpty)
          'providerProductId': providerProductId.trim(),
        if (couponCode.trim().isNotEmpty)
          'couponCode': couponCode.trim().toUpperCase(),
      },
    );
  }

  ProPurchaseResultModel _purchaseResult({
    required Map<String, dynamic> order,
    required String fallbackOrderNumber,
    required String courseName,
    required int lessonCount,
  }) {
    final String status = _stringValue(order['status']).toLowerCase();
    if (status != 'paid' && status != 'completed') {
      throw StateError('The course purchase has not been verified as paid.');
    }
    final String orderNumber = _stringValue(
      order['orderNumber'],
      fallback: fallbackOrderNumber,
    );
    final Map<String, dynamic> storeProduct = proJsonMap(order['storeProduct']);
    final String accessType = _stringValue(storeProduct['accessType']);
    final int durationDays = _intValue(storeProduct['durationDays']);
    final String lessonSummary = lessonCount > 0
        ? ' and its $lessonCount lessons'
        : '';
    final String description;
    if (accessType == 'lifetime') {
      description =
          'Lifetime access to $courseName$lessonSummary is now active.';
    } else if (accessType == 'time_limited' && durationDays > 0) {
      description =
          'Your $durationDays-day access to $courseName$lessonSummary is now active. Subscription renewals may extend access.';
    } else {
      description = 'Your access to $courseName$lessonSummary is now active.';
    }
    return ProPurchaseResultModel(
      orderId: orderNumber,
      statusLabel: 'Status: ${_titleCase(status)}',
      title: 'Course Unlocked!',
      description: description,
      buttonLabel: 'Start Learning Now',
    );
  }

  Map<String, dynamic> _responseMap(Response<dynamic> response) {
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw DioException(
      requestOptions: response.requestOptions,
      message: 'response_is_not_a_valid_json_object_1'.tr,
    );
  }

  String _formatPrice(ProCurrency currency, dynamic amount) {
    final double parsed = double.tryParse(amount?.toString() ?? '') ?? 0;
    return currency == ProCurrency.bdt
        ? '৳${parsed.toStringAsFixed(2)}'
        : '€${parsed.toStringAsFixed(2)}';
  }

  String _stringValue(dynamic value, {String fallback = ''}) {
    final String text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  int _intValue(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _titleCase(String value) {
    final String clean = value.trim();
    if (clean.isEmpty) return 'COMPLETED';
    return '${clean[0].toUpperCase()}${clean.substring(1).toLowerCase()}';
  }
}
