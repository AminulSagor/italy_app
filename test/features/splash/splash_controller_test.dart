import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/localization/translation_service.dart';
import 'package:italir_pothe/core/services/storage_service.dart';
import 'package:italir_pothe/features/splash/splash_controller.dart';
import 'package:italir_pothe/routes/app_routes.dart';

class _DelayedStorageService extends StorageService {
  final Completer<void> persistence = Completer<void>();

  @override
  String? get savedAppLocale => null;

  @override
  Future<void> setFirstTimeUser(bool value) => persistence.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets('onboarding navigation does not wait for persistence', (
    WidgetTester tester,
  ) async {
    final _DelayedStorageService storage = _DelayedStorageService();
    Get.put<StorageService>(storage);
    Get.put<TranslationService>(TranslationService(storageService: storage));
    final SplashController controller = SplashController();

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.splash,
        getPages: <GetPage<dynamic>>[
          GetPage<dynamic>(
            name: AppRoutes.splash,
            page: () => const Text('onboarding'),
          ),
          GetPage<dynamic>(
            name: AppRoutes.login,
            page: () => const Text('login'),
          ),
        ],
      ),
    );

    final Future<void> navigation = controller.onSkipTap();
    await tester.pumpAndSettle();

    expect(find.text('login'), findsOneWidget);
    expect(storage.persistence.isCompleted, isFalse);

    storage.persistence.complete();
    await navigation;
    controller.onClose();
  });
}
