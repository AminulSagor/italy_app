import 'dart:async';
import 'dart:io' show Platform;

import 'package:get/get.dart';
import 'package:screen_protector/screen_protector.dart';

import 'ios_runtime_configuration_service.dart';

class ScreenProtectionService extends GetxService {
  bool _isProtected = false;
  bool _appliedProtection = false;
  String _protectionReason = 'route_change';
  Future<void> _protectionTransition = Future<void>.value();

  Future<void> updateForRoute(String? routeName) async {
    final String route = routeName?.trim() ?? '';

    // Keep the current protection state for unnamed nested routes.
    if (route.isEmpty) return;

    const Set<String> screenshotAllowedCourseRoutes = <String>{
      '/courses/pro/order-summary',
      '/courses/pro/checkout',
      '/courses/pro/purchase-success',
    };

    final bool isCourseRoute =
        route == '/courses' || route.startsWith('/courses/');
    final bool shouldProtect =
        isCourseRoute && !screenshotAllowedCourseRoutes.contains(route);

    if (Platform.isIOS &&
        isCourseRoute &&
        Get.isRegistered<IosRuntimeConfigurationService>()) {
      unawaited(
        Get.find<IosRuntimeConfigurationService>().refreshIfStale(),
      );
    }

    await _setProtection(shouldProtect, reason: 'route_change');
  }

  Future<void> enable() =>
      _setProtection(true, reason: 'explicit_enable');

  Future<void> disable() =>
      _setProtection(false, reason: 'explicit_disable');

  Future<void> _setProtection(
    bool shouldProtect, {
    required String reason,
  }) {
    _isProtected = shouldProtect;
    _protectionReason = reason;
    _protectionTransition = _protectionTransition
        .catchError((Object _) {
          // A failed platform transition must not prevent later routes from
          // applying their required screenshot-protection state.
        })
        .then((_) => _applyLatestProtectionState());
    return _protectionTransition;
  }

  Future<void> _applyLatestProtectionState() async {
    while (_appliedProtection != _isProtected) {
      final bool shouldProtect = _isProtected;
      final String reason = _protectionReason;
      final IosRuntimeConfigurationService? diagnostics =
          Get.isRegistered<IosRuntimeConfigurationService>()
          ? Get.find<IosRuntimeConfigurationService>()
          : null;
      diagnostics?.recordDiagnostic(
        'screen_protection',
        shouldProtect
            ? 'protection_enable_requested'
            : 'protection_disable_requested',
        'started',
        attributes: <String, Object?>{'reason': reason},
      );
      try {
        if (shouldProtect) {
          await ScreenProtector.preventScreenshotOn();
        } else {
          await ScreenProtector.preventScreenshotOff();
        }
        _appliedProtection = shouldProtect;
        diagnostics?.recordDiagnostic(
          'screen_protection',
          shouldProtect ? 'protection_enabled' : 'protection_disabled',
          'success',
          attributes: <String, Object?>{'reason': reason},
        );
      } catch (_) {
        diagnostics?.recordDiagnostic(
          'screen_protection',
          shouldProtect
              ? 'protection_enable_failed'
              : 'protection_disable_failed',
          'failure',
          attributes: <String, Object?>{'reason': reason},
        );
        rethrow;
      }
    }
  }

  @override
  void onClose() {
    _isProtected = false;
    _protectionTransition = _protectionTransition
        .catchError((Object _) {})
        .then((_) => ScreenProtector.preventScreenshotOff());
    super.onClose();
  }
}
