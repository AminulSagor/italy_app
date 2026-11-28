import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/localization/translation_service.dart';
import '../../core/bootstrap/startup_diagnostics.dart';
import '../../core/services/storage_service.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  final TranslationService _translationService = Get.find<TranslationService>();

  final StorageService _storageService = Get.find<StorageService>();

  final PageController pageController = PageController();

  final RxInt currentPage = 0.obs;

  late final RxString selectedLanguage;

  static const int totalPages = 3;

  bool _isNavigating = false;

  @override
  void onInit() {
    super.onInit();

    selectedLanguage = _translationService.selectedLabel;
  }

  bool get isFirstPage => currentPage.value == 0;

  bool get isLastPage => currentPage.value == totalPages - 1;

  void onPageChanged(int index) {
    if (index < 0 || index >= totalPages) {
      return;
    }

    currentPage.value = index;
  }

  Future<void> onPrimaryButtonTap() async {
    if (_isNavigating) {
      return;
    }

    if (isLastPage) {
      await _finishOnboardingAndNavigate(AppRoutes.signup);
      return;
    }

    if (!pageController.hasClients) {
      return;
    }

    await pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> onSkipTap() async {
    await _finishOnboardingAndNavigate(AppRoutes.login);
  }

  Future<void> onAlreadyHaveAccountTap() async {
    await _finishOnboardingAndNavigate(AppRoutes.login);
  }

  Future<void> setLanguage(String value) async {
    await _translationService.setLanguageLabel(value);
  }

  Future<void> _finishOnboardingAndNavigate(String routeName) async {
    if (_isNavigating) {
      return;
    }

    _isNavigating = true;

    try {
      Get.offAllNamed(routeName);
    } catch (error, stackTrace) {
      _isNavigating = false;
      await StartupDiagnostics.recordFailure(
        'onboarding_navigation',
        error,
        stackTrace,
      );
      return;
    }

    try {
      // Persistence must not hold the user on the onboarding screen. If this
      // write fails, the safe fallback is to show onboarding again next launch.
      await _storageService
          .setFirstTimeUser(false)
          .timeout(const Duration(seconds: 5));
    } catch (error, stackTrace) {
      await StartupDiagnostics.recordFailure(
        'onboarding_persistence',
        error,
        stackTrace,
      );
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
