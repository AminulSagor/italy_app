import 'package:get/get.dart';
import 'package:screen_protector/screen_protector.dart';

class ScreenProtectionService extends GetxService {
  bool _isProtected = false;
  bool _appliedProtection = false;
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

    await _setProtection(shouldProtect);
  }

  Future<void> enable() => _setProtection(true);

  Future<void> disable() => _setProtection(false);

  Future<void> _setProtection(bool shouldProtect) {
    _isProtected = shouldProtect;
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
      if (shouldProtect) {
        await ScreenProtector.preventScreenshotOn();
      } else {
        await ScreenProtector.preventScreenshotOff();
      }
      _appliedProtection = shouldProtect;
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
