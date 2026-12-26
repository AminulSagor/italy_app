import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/localization/app_translations.dart';
import 'package:italir_pothe/core/models/rewarded_ads_models.dart';
import 'package:italir_pothe/core/services/native_ads/native_ads_service.dart';
import 'package:italir_pothe/core/themes/app_theme.dart';
import 'package:italir_pothe/features/courses/models/course_catalog_models.dart';
import 'package:italir_pothe/features/courses/services/course_catalog_api_service.dart';
import 'package:italir_pothe/features/home/controllers/home_controller.dart';
import 'package:italir_pothe/features/home/models/home_models.dart';
import 'package:italir_pothe/features/home/redesign/home_courses_controller.dart';
import 'package:italir_pothe/features/home/redesign/home_redesign_content.dart';
import 'package:italir_pothe/features/home/redesign/home_webinar_controller.dart';
import 'package:italir_pothe/features/home/views/home_view.dart';
import 'package:italir_pothe/features/home/widgets/home_info_cards.dart';
import 'package:italir_pothe/features/webinar/models/webinar_models.dart';
import 'package:italir_pothe/features/webinar/services/webinar_api_service.dart';

import '../../load_app_fonts.dart';

class _FakeHomeController extends GetxController implements HomeController {
  @override
  final Rx<HomeDashboardModel> dashboard = HomeDashboardModel.initial.obs;
  @override
  final RxBool hasLoadedOnce = true.obs;
  @override
  final RxBool isRefreshing = false.obs;
  @override
  final RxString errorMessage = ''.obs;
  @override
  bool get isInitialLoading => false;
  @override
  Future<void> refreshDashboard() async {}
  @override
  Future<void> openCurrentChapter() async {}
  @override
  void openQuickTool(HomeToolModel tool) {}
  @override
  void openCareerTracks() {}
  @override
  void openCareerTrack(HomeWorkItemModel item) {}
  @override
  Future<void> openWhatsAppSupport() async {}
  @override
  void openWebinars() {}
  @override
  void openAiTutor() {}
  @override
  void openDailyChallenges() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyCatalogService implements CourseCatalogApiService {
  @override
  Future<CourseCatalogPageModel> fetchCourses({
    required int page,
    required int limit,
    String search = '',
    bool includeUserAccess = false,
  }) async => CourseCatalogPageModel.fromJson(const <String, dynamic>{});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyWebinarService implements WebinarApiService {
  @override
  Future<WebinarListResponseModel> getLiveWebinars({
    int page = 1,
    int limit = 10,
  }) async => WebinarListResponseModel.fromJson(const <String, dynamic>{});
  @override
  Future<WebinarListResponseModel> getUpcomingWebinars({
    int page = 1,
    int limit = 10,
  }) async => WebinarListResponseModel.fromJson(const <String, dynamic>{});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAdsService extends GetxService implements NativeAdsService {
  @override
  final Rxn<RewardedAdsConfiguration> configuration =
      Rxn<RewardedAdsConfiguration>();
  @override
  bool canRequestPlacement(NativeAdPlacement placement) => false;
  @override
  void release(String slotId) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the server switch moves between the new and previous Home', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 884);
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    Get.testMode = true;
    Get.addTranslations(appTranslations);
    Get.locale = const Locale('en', 'US');
    Get.put<NativeAdsService>(_NoAdsService());
    final _FakeHomeController home = _FakeHomeController();
    Get.put<HomeController>(home);
    Get.put(
      HomeCoursesController(
        courseCatalogApiService: _EmptyCatalogService(),
        homeController: home,
      ),
    );
    Get.put(
      HomeWebinarController(
        webinarApiService: _EmptyWebinarService(),
        homeController: home,
      ),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 884),
        builder: (_, _) => GetMaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en', 'US'),
          home: const HomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeRedesignContent), findsOneWidget);
    expect(find.byType(StreakCard), findsNothing);

    home.dashboard.value = home.dashboard.value.copyWith(
      isRedesignEnabled: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeRedesignContent), findsNothing);
    expect(find.byType(StreakCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
