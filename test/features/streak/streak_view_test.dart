import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/localization/app_translations.dart';
import 'package:italir_pothe/core/themes/app_theme.dart';
import 'package:italir_pothe/features/home/controllers/home_controller.dart';
import 'package:italir_pothe/features/home/models/home_models.dart';
import 'package:italir_pothe/features/practice_hub/models/daily_challenge_models.dart';
import 'package:italir_pothe/features/streak/streak_api_service.dart';
import 'package:italir_pothe/features/streak/streak_controller.dart';
import 'package:italir_pothe/features/streak/streak_models.dart';
import 'package:italir_pothe/features/streak/streak_view.dart';
import 'package:italir_pothe/features/streak/widgets/streak_restore_dialog.dart';

import '../../load_app_fonts.dart';

final DateTime _today = DateTime(2026, 12, 16, 10);

class _FakeHome extends GetxController implements HomeController {
  @override
  final Rx<HomeDashboardModel> dashboard = HomeDashboardModel.initial.obs;
  @override
  Future<void> reloadAfterProgressChange() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 21 days were lost and [missed] days followed.
StreakRestoreOfferModel _offer({int missed = 1, int available = 2}) =>
    StreakRestoreOfferModel(
      lostStreakDays: 21,
      missedDays: missed,
      requiredFreezes: missed,
      availableFreezes: available,
      restoredStreakDays: 21 + missed,
    );

class _FakeApi implements StreakApiService {
  _FakeApi({required this.current, this.lastDate, this.history, this.offer});

  int current;
  String? lastDate;
  StreakRestoreOfferModel? offer;
  int? spentFreezes;
  final Map<DateTime, StreakHistoryDay>? history;

  @override
  Future<DailyChallengeDashboardModel> fetchToday(DateTime today) async =>
      DailyChallengeDashboardModel.fromJson(<String, dynamic>{
        'totalXp': 340,
        'streak': <String, dynamic>{
          'currentDays': current,
          'longestDays': 28,
          'streakFreezeCount': 2,
          'lastActivityDate': ?lastDate,
        },
        'streakRestore': offer?.toJson(),
      });

  @override
  Future<void> restoreStreak({
    required int freezeCount,
    required DateTime today,
  }) async {
    spentFreezes = freezeCount;
    current = offer!.restoredStreakDays;
    lastDate = '2026-12-15';
    offer = null;
  }

  @override
  Future<Map<DateTime, StreakHistoryDay>?> fetchHistory({
    required DateTime from,
    required DateTime to,
  }) async => history;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Activity on the 21 days that end with [last].
Map<DateTime, StreakHistoryDay> _history(DateTime last, {Set<int>? skip}) =>
    <DateTime, StreakHistoryDay>{
      for (int back = 0; back < 21; back++)
        if (!(skip ?? <int>{}).contains(back))
          StreakCalendar.addDays(last, -back): const StreakHistoryDay(
            isActive: true,
            xp: 50,
            items: <StreakHistoryItem>[
              StreakHistoryItem(title: 'Daily Speaking Sprint (5 min)', xp: 25),
              StreakHistoryItem(title: 'Numbers, Prices & Bargaining', xp: 25),
            ],
          ),
    };

StreakCalendar _calendar({
  required int current,
  String? lastDate,
  Map<DateTime, StreakHistoryDay>? history,
  StreakRestoreOfferModel? offer,
}) => StreakCalendar(
  streak: DailyChallengeStreakModel(
    currentDays: current,
    longestDays: 28,
    streakFreezeCount: 2,
    lastActivityDate: lastDate,
  ),
  now: _today,
  history: history,
  restoreOffer: offer,
);

Future<StreakController> _open(
  WidgetTester tester,
  _FakeApi api, {
  double width = 390,
  double textScale = 1,
  Locale locale = const Locale('en', 'US'),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 1100);
  addTearDown(tester.view.reset);
  addTearDown(Get.reset);
  Get.testMode = true;
  Get.addTranslations(appTranslations);
  Get.locale = locale;
  Get.put<HomeController>(_FakeHome());
  final StreakController controller = Get.put(
    StreakController(apiService: api, clock: () => _today),
  );
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 1100),
        textScaler: TextScaler.linear(textScale),
      ),
      child: ScreenUtilInit(
        designSize: const Size(390, 884),
        minTextAdapt: true,
        useInheritedMediaQuery: true,
        builder: (_, _) => GetMaterialApp(
          useInheritedMediaQuery: true,
          theme: AppTheme.lightTheme,
          locale: locale,
          home: const StreakView(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return controller;
}

void main() {
  setUpAll(loadAppFonts);

  test('marks a running streak, protected days and rest days', () {
    final StreakCalendar calendar = _calendar(
      current: 21,
      lastDate: '2026-12-16',
      history: _history(DateTime(2026, 12, 16), skip: <int>{5}),
    );
    expect(calendar.stateOf(_today), StreakDayState.today);
    expect(calendar.streakDayNumber(_today), 21);
    expect(calendar.stateOf(DateTime(2026, 12, 11)), StreakDayState.frozen);
    expect(calendar.stateOf(DateTime(2026, 11, 25)), StreakDayState.rest);
    expect(calendar.stateOf(DateTime(2026, 12, 17)), StreakDayState.upcoming);
    expect(calendar.activeDaysIn(DateTime(2026, 12)), 15);
    expect(calendar.reachedMilestone, 21);
  });

  test('finds the missed day and the length of the lost streak', () {
    final StreakCalendar calendar = _calendar(
      current: 0,
      history: _history(DateTime(2026, 12, 14)),
    );
    expect(calendar.isLost, isTrue);
    expect(calendar.missedDay, DateTime(2026, 12, 15));
    expect(calendar.previousStreakDays, 21);
  });

  test('marks every missed day of a streak that can be restored', () {
    final StreakCalendar lost = _calendar(current: 0, offer: _offer(missed: 5));
    expect(lost.missedDay, DateTime(2026, 12, 11));
    expect(lost.missedDaysIn(_today), 5);
    expect(lost.stateOf(DateTime(2026, 12, 15)), StreakDayState.missed);
    expect(lost.previousStreakDays, 21);
    expect(lost.restoreOffer!.freezesToBuy, 3);

    // Two days were learned after the loss.
    final StreakCalendar running = _calendar(
      current: 2,
      lastDate: '2026-12-16',
      offer: _offer(missed: 5),
    );
    expect(running.missedDay, DateTime(2026, 12, 10));
    expect(running.stateOf(DateTime(2026, 12, 14)), StreakDayState.missed);
    expect(running.stateOf(DateTime(2026, 12, 15)), StreakDayState.active);
  });

  test('without past days it shows only the running streak', () {
    final StreakCalendar calendar = _calendar(
      current: 3,
      lastDate: '2026-12-16',
    );
    expect(calendar.stateOf(DateTime(2026, 12, 14)), StreakDayState.active);
    expect(calendar.stateOf(DateTime(2026, 12, 13)), StreakDayState.rest);
    expect(calendar.xpFor(_today), isNull);
  });

  testWidgets('browses days and months', (WidgetTester tester) async {
    final StreakController controller = await _open(
      tester,
      _FakeApi(
        current: 21,
        lastDate: '2026-12-16',
        history: _history(DateTime(2026, 12, 16)),
      ),
    );
    expect(find.text('21 Days'), findsOneWidget);
    expect(find.text('16 active days'), findsOneWidget);
    expect(find.text('Active Streak · Today (Day 21)'), findsOneWidget);

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('Thursday, Dec 10'), findsOneWidget);

    // Future days cannot be opened.
    await tester.tap(find.text('20'));
    expect(controller.selectedDay.value, DateTime(2026, 12, 10));

    await tester.fling(find.text('December 2026'), const Offset(200, 0), 900);
    await tester.pumpAndSettle();
    await tester.tap(find.text('November 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mar'));
    await tester.pumpAndSettle();
    expect(find.text('March 2026'), findsOneWidget);
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    expect(find.text('Rest Day'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a single day is not written as plural', (
    WidgetTester tester,
  ) async {
    await _open(tester, _FakeApi(current: 1, lastDate: '2026-12-16'));
    expect(find.text('1 Day'), findsOneWidget);
    expect(find.text('1 active day'), findsOneWidget);
  });

  testWidgets('a lost streak offers the freeze popup', (
    WidgetTester tester,
  ) async {
    final _FakeApi api = _FakeApi(
      current: 0,
      history: _history(DateTime(2026, 12, 14)),
      offer: _offer(),
    );
    await _open(tester, api);
    expect(find.text('Streak Missed'), findsOneWidget);
    expect(find.text('Tuesday, Dec 15'), findsOneWidget);

    await tester.tap(find.text('Activate Freeze'));
    await tester.pumpAndSettle();
    expect(find.byType(StreakRestoreDialog), findsOneWidget);
    await tester.tap(find.text('Not Now'));
    await tester.pumpAndSettle();
    expect(find.byType(StreakRestoreDialog), findsNothing);

    await tester.tap(find.text('Activate Freeze'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use Streak Freeze'));
    await tester.pumpAndSettle();
    expect(api.spentFreezes, 1);
    expect(find.text('22 Days'), findsOneWidget);
    expect(find.text('Streak Missed'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the popup asks for the freezes that are missing', (
    WidgetTester tester,
  ) async {
    await _open(tester, _FakeApi(current: 0, offer: _offer(missed: 5)));
    expect(find.text('Friday, Dec 11'), findsOneWidget);

    await tester.tap(find.text('Activate Freeze'));
    await tester.pumpAndSettle();
    expect(find.text('Get Streak Freezes: 3'), findsOneWidget);
    expect(find.text('5 Freezes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no freeze is offered when nothing can be restored', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      _FakeApi(current: 0, history: _history(DateTime(2026, 12, 14))),
    );
    expect(find.text('Streak Missed'), findsOneWidget);
    expect(find.text('Activate Freeze'), findsNothing);
  });

  for (final (Locale locale, double width, double scale)
      in const <(Locale, double, double)>[
        (Locale('bn', 'BD'), 320, 1.3),
        (Locale('it', 'IT'), 320, 1.3),
        (Locale('en', 'US'), 800, 1),
      ]) {
    testWidgets('fits $locale at $width px, text x$scale', (
      WidgetTester tester,
    ) async {
      final StreakController controller = await _open(
        tester,
        _FakeApi(current: 0, offer: _offer(missed: 12, available: 0)),
        locale: locale,
        width: width,
        textScale: scale,
      );
      controller.isPickingMonth.value = true;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      showStreakRestoreDialog(controller.calendar.value!);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
