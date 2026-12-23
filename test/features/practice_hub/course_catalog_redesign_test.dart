import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/localization/app_translations.dart';
import 'package:italir_pothe/core/themes/app_theme.dart';
import 'package:italir_pothe/features/courses/models/course_catalog_models.dart';
import 'package:italir_pothe/features/courses/models/course_models.dart';
import 'package:italir_pothe/features/courses/services/course_catalog_api_service.dart';
import 'package:italir_pothe/features/practice_hub/sub_features/course_catalog/controllers/course_catalog_controller.dart';
import 'package:italir_pothe/features/practice_hub/sub_features/course_catalog/views/course_catalog_redesign_view.dart';

import '../../load_app_fonts.dart';

CourseCardModel _course(
  String id,
  String title,
  String subtitle, {
  int done = 0,
  int total = 20,
}) => CourseCardModel(
  id: id,
  courseId: id,
  chapterId: '',
  title: title,
  subtitle: subtitle,
  progressLabel: '',
  progress: done / total,
  statusLabel: '',
  state: CourseCardState.active,
  completedLessons: done,
  totalLessons: total,
  isEnrolled: done > 0,
);

/// Two pages, so filters must load the second page themselves.
class _FakeCatalogService implements CourseCatalogApiService {
  final List<List<CourseCardModel>> pages = <List<CourseCardModel>>[
    <CourseCardModel>[
      _course('a', 'Essential Italian Conversation Basics', 'A1', done: 12),
      _course('b', 'Everyday Italian Travel & Culture', 'A2', done: 3),
    ],
    <CourseCardModel>[
      _course('c', 'CILS A2: Citizenship & Exam Mastery', 'Exam', done: 8),
      _course('d', 'Conversational Fluency & Media', 'B1'),
    ],
  ];

  @override
  Future<CourseCatalogPageModel> fetchCourses({
    required int page,
    required int limit,
    String search = '',
    bool includeUserAccess = false,
  }) async {
    expect(includeUserAccess, isTrue);
    return CourseCatalogPageModel(
      items: pages[page - 1],
      meta: CourseCatalogMetaModel(
        page: page,
        limit: limit,
        total: 4,
        totalPages: 2,
      ),
    );
  }

  @override
  Future<CourseCardModel> fetchCourseProgress(CourseCardModel course) async =>
      course;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(loadAppFonts);

  for (final (double width, String language, String country)
      in <(double, String, String)>[
        (394, 'en', 'US'),
        (320, 'bn', 'BD'),
        (800, 'it', 'IT'),
      ]) {
    testWidgets('All Courses lists and filters at $width px, $language', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1000);
      addTearDown(tester.view.reset);
      addTearDown(Get.reset);
      Get.testMode = true;
      Get.addTranslations(appTranslations);
      Get.locale = Locale(language, country);
      final CourseCatalogController controller = Get.put(
        CourseCatalogController(
          courseCatalogApiService: _FakeCatalogService(),
          includeUserAccess: true,
        ),
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 884),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.lightTheme,
            locale: Locale(language, country),
            home: const CourseCatalogRedesignView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('hr_all_courses'.tr), findsOneWidget);
      expect(find.byType(AllCoursesCard), findsWidgets);

      controller.selectFilter('CILS');
      await tester.pumpAndSettle();
      expect(controller.filteredCourses.map((c) => c.id), <String>['c']);

      controller.selectFilter(CourseCatalogController.inProgressFilter);
      await tester.pumpAndSettle();
      expect(controller.filteredCourses.map((c) => c.id), <String>[
        'a',
        'b',
        'c',
      ]);
      expect(tester.takeException(), isNull);
    });
  }
}
