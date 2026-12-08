import 'dart:async';
import 'dart:io' show Platform;

import 'package:get/get.dart';
import 'package:screen_protector/screen_protector.dart';

import 'ios_runtime_configuration_service.dart';

class ScreenProtectionService extends GetxService {
  bool _isProtected = false;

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

    if (_isProtected == shouldProtect) return;

    _isProtected = shouldProtect;

    if (shouldProtect) {
      await _setProtection(enabled: true, reason: 'route_change');
    } else {
      await _setProtection(enabled: false, reason: 'route_change');
    }
  }

  Future<void> enable() async {
    if (_isProtected) return;
    _isProtected = true;
    await _setProtection(enabled: true, reason: 'explicit_enable');
  }

  Future<void> disable() async {
    if (!_isProtected) {
      return;
    }

    _isProtected = false;
    await _setProtection(enabled: false, reason: 'explicit_disable');
  }

  Future<void> _setProtection({
    required bool enabled,
    required String reason,
  }) async {
    final IosRuntimeConfigurationService? diagnostics =
        Get.isRegistered<IosRuntimeConfigurationService>()
        ? Get.find<IosRuntimeConfigurationService>()
        : null;
    diagnostics?.recordDiagnostic(
      'screen_protection',
      enabled ? 'protection_enable_requested' : 'protection_disable_requested',
      'started',
      attributes: <String, Object?>{'reason': reason},
    );
    try {
      if (enabled) {
        await ScreenProtector.preventScreenshotOn();
      } else {
        await ScreenProtector.preventScreenshotOff();
      }
      diagnostics?.recordDiagnostic(
        'screen_protection',
        enabled ? 'protection_enabled' : 'protection_disabled',
        'success',
        attributes: <String, Object?>{'reason': reason},
      );
    } catch (_) {
      diagnostics?.recordDiagnostic(
        'screen_protection',
        enabled ? 'protection_enable_failed' : 'protection_disable_failed',
        'failure',
        attributes: <String, Object?>{'reason': reason},
      );
      rethrow;
    }
  }

  @override
  void onClose() {
    ScreenProtector.preventScreenshotOff();
    super.onClose();
  }
}
