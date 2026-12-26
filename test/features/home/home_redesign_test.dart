import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/localization/app_translations.dart';
import 'package:italir_pothe/core/themes/app_theme.dart';
import 'package:italir_pothe/core/widgets/app_redesign_navigation.dart';
import 'package:italir_pothe/core/widgets/coming_soon_view.dart';
import 'package:italir_pothe/features/courses/models/course_models.dart';
import 'package:italir_pothe/features/home/models/home_models.dart';
import 'package:italir_pothe/features/home/redesign/home_courses_controller.dart';
import 'package:italir_pothe/features/home/redesign/home_redesign_content.dart';
import 'package:italir_pothe/features/home/redesign/home_streak_week.dart';

import '../../load_app_fonts.dart';

// Saturday 19 December 2026, in the week starting Monday the 14th.
final DateTime _saturday = DateTime(2026, 12, 19, 10);

Map<String, dynamic> _dashboardJson({
  required int streakDays,
  int? longest,
  String? lastDate,
  Set<int> learnedDays = const <int>{},
  Object? enabled,
}) => <String, dynamic>{
  'overview': <String, dynamic>{
    'totalSeconds': 3600,
    'days': <Map<String, dynamic>>[
      for (int day = 14; day <= 20; day++)
        <String, dynamic>{
          'date': '2026-12-$day',
          'durationSeconds': learnedDays.contains(day) ? 600 : 0,
        },
    ],
  },
  'streakDays': streakDays,
  'longestStreakDays': ?longest,
  'lastStreakDate': ?lastDate,
  'homeRedesignEnabled': ?enabled,
  'totalXp': 340,
  'dailyChallenges': <String, dynamic>{'completed': 2, 'total': 3},
  'guideVideo': <String, dynamic>{'videoId': 'dQw4w9WgXcQ'},
  'webinar': <String, dynamic>{
    'id': 'w1',
    'title': 'Speaking Italian at work',
    'hostTeacherName': 'Giulia',
    'dateTime': '2026-12-21T15:00:00Z',
  },
};

CourseCardModel _course(String id, double progress) => CourseCardModel(
  id: id,
  courseId: id,
  chapterId: '',
  title: 'Level A1: Essential Italian Conversation Basics $id',
  subtitle: '',
  progressLabel: '',
  progress: progress,
  statusLabel: '',
  state: CourseCardState.active,
);

class _Translations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => appTranslations;
}

void main() {
  setUpAll(loadAppFonts);

  group('server switch', () {
    test('is on when an older backend omits it, and off only for false', () {
      expect(
        HomeDashboardModel.fromJson(
          _dashboardJson(streakDays: 0),
        ).isRedesignEnabled,
        isTrue,
      );
      expect(
        HomeDashboardModel.fromJson(
          _dashboardJson(streakDays: 0, enabled: false),
        ).isRedesignEnabled,
        isFalse,
      );
    });
  });

  group('HomeStreakWeek', () {
    HomeStreakWeek week(Map<String, dynamic> json) =>
        HomeStreakWeek.fromDashboard(
          HomeDashboardModel.fromJson(json),
          now: _saturday,
        );

    test('marks an active streak up to today', () {
      final HomeStreakWeek result = week(
        _dashboardJson(streakDays: 21, longest: 28, lastDate: '2026-12-19'),
      );
      expect(result.isLost, isFalse);
      expect(result.goalCount, 6);
      expect(result.days[5].state, HomeStreakDayState.doneToday);
      expect(result.days[6].state, HomeStreakDayState.upcoming);
    });

    test('keeps today pending when the last streak day is yesterday', () {
      final HomeStreakWeek result = week(
        _dashboardJson(streakDays: 2, lastDate: '2026-12-18'),
      );
      expect(result.goalCount, 2);
      expect(result.days[2].state, HomeStreakDayState.inactive);
      expect(result.days[3].state, HomeStreakDayState.done);
      expect(result.days[5].state, HomeStreakDayState.upcoming);
    });

    test('shows the missed day after a streak is lost', () {
      final HomeStreakWeek result = week(
        _dashboardJson(
          streakDays: 0,
          longest: 21,
          learnedDays: <int>{14, 15, 16, 17},
        ),
      );
      expect(result.isLost, isTrue);
      expect(result.goalCount, 0);
      expect(result.days[4].state, HomeStreakDayState.missed);
    });

    test('does not tell a new learner that a streak was lost', () {
      expect(week(_dashboardJson(streakDays: 0, longest: 0)).isLost, isFalse);
      expect(week(_dashboardJson(streakDays: 0)).isLost, isFalse);
    });
  });

  test('carousel puts the current course first, then started courses', () {
    const HomeChapterModel current = HomeChapterModel(
      lessonId: 'l',
      courseId: 'c',
      chapterId: 'ch',
      courseTitle: 'Current',
      chapterTitle: '',
      lessonTitle: '',
      subtitle: '',
      progress: 0.5,
    );
    final List<CourseCardModel> courses = <CourseCardModel>[
      _course('a', 0),
      _course('b', 0.4),
      _course('c', 0.1),
    ];
    List<String> ids(List<CourseCardModel> items) =>
        items.map((CourseCardModel item) => item.id).toList();

    expect(ids(HomeCoursesController.orderCourses(courses, current)), <String>[
      'c',
      'b',
      'a',
    ]);
    expect(
      ids(
        HomeCoursesController.orderCourses(const <CourseCardModel>[], current),
      ),
      <String>['c'],
    );
  });

  for (final (String locale, double width, double textScale)
      in <(String, double, double)>[
        ('en_US', 390, 1),
        ('bn_BD', 320, 1),
        ('it_IT', 320, 1.3),
        ('en_US', 800, 1),
      ]) {
    testWidgets('Home fits $locale at ${width}px, text x$textScale', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 884);
      addTearDown(tester.view.reset);
      Get.testMode = true;
      Get.addTranslations(appTranslations);
      final List<String> parts = locale.split('_');
      Get.locale = Locale(parts.first, parts.last);

      final List<String> examTaps = <String>[];
      final List<int> tabTaps = <int>[];
      void ignore() {}

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 884),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => GetMaterialApp(
            theme: AppTheme.lightTheme,
            translations: _Translations(),
            locale: Locale(parts.first, parts.last),
            home: Builder(
              builder: (BuildContext context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: Scaffold(
                  bottomNavigationBar: AppRedesignBottomBar(
                    selectedIndex: 0,
                    onTap: tabTaps.add,
                  ),
                  body: HomeRedesignContent(
                    data: HomeDashboardModel.fromJson(
                      _dashboardJson(
                        streakDays: 21,
                        longest: 28,
                        lastDate: '2026-12-19',
                      ),
                    ),
                    courses: <CourseCardModel>[
                      _course('a', 0.6),
                      _course('b', 0),
                    ],
                    now: _saturday,
                    actions: HomeRedesignActions(
                      onRefresh: () async {},
                      onViewAllCourses: ignore,
                      onCourse: (_) {},
                      onPlayAndLearn: () => Get.to<void>(
                        () => ComingSoonView(title: 'hr_play_learn'.tr),
                      ),
                      onImportantVerbs: ignore,
                      onSurvivalItalian: ignore,
                      onCareerTracks: ignore,
                      onCefrTest: () => examTaps.add('cefr'),
                      onCils: () => examTaps.add('cils'),
                      onDailyStreak: () => examTaps.add('streak'),
                      onDailyChallenges: ignore,
                      onWebinar: ignore,
                      onWhatsApp: ignore,
                      onWatchVideos: ignore,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      for (final IconData icon in <IconData>[
        Icons.home_rounded,
        Icons.assignment_outlined,
        Icons.emoji_events_outlined,
        Icons.business_center_outlined,
      ]) {
        await tester.tap(find.byIcon(icon));
      }
      expect(tabTaps, <int>[0, 1, 3, 4]);
      expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);

      for (final String title in <String>[
        'hr_cefr_test'.tr,
        'CILS',
        'hr_day_streak'.trParams(<String, String>{'count': '21'}),
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.pump();
        await tester.tap(find.text(title));
      }
      expect(examTaps, <String>['cefr', 'cils', 'streak']);

      // Home shows only what the design contains.
      expect(find.text('hr_watch_videos'.tr), findsOneWidget);
      expect(find.text('Speaking Italian at work'), findsNothing);
      expect(find.text('cv_services'.tr), findsNothing);
      expect(find.text('ai_tutor_1'.tr), findsNothing);

      final Finder playAndLearn = find.text('hr_play_learn'.tr);
      await tester.ensureVisible(playAndLearn);
      await tester.pump();
      await tester.tap(playAndLearn);
      await tester.pumpAndSettle();
      expect(find.text('hr_coming_soon'.tr), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
