import 'dart:async';

import 'package:get/get.dart';

import '../../core/services/api_error_handler.dart';
import '../practice_hub/models/daily_challenge_models.dart';
import 'streak_api_service.dart';
import 'streak_models.dart';

class StreakController extends GetxController {
  StreakController({required this._apiService, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final StreakApiService _apiService;
  final DateTime Function() _clock;

  final Rxn<StreakCalendar> calendar = Rxn<StreakCalendar>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  late final Rx<DateTime> month = Rx<DateTime>(_monthOf(_clock()));
  late final Rx<DateTime> selectedDay = Rx<DateTime>(
    StreakCalendar.dateOnly(_clock()),
  );
  final RxBool isPickingMonth = false.obs;
  bool _isRestoring = false;

  static DateTime _monthOf(DateTime date) => DateTime(date.year, date.month);

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final DateTime now = _clock();
      final ApiResult<StreakCalendar> result =
          await ApiErrorHandler.call<StreakCalendar>(() async {
            // Loading today first lets the server settle an expired streak.
            final DailyChallengeDashboardModel today = await _apiService
                .fetchToday(now);
            final Map<DateTime, StreakHistoryDay>? history = await _apiService
                .fetchHistory(from: DateTime(now.year - 1), to: now);
            return StreakCalendar(
              streak: today.streak,
              now: now,
              history: history,
              totalXp: today.totalXp,
              restoreOffer: today.streakRestore,
              completedToday: <StreakHistoryItem>[
                for (final DailyChallengeTaskModel task in today.tasks)
                  if (task.isCompleted)
                    StreakHistoryItem(title: task.title, xp: task.rewardXp),
              ],
            );
          }, showError: false);
      if (isClosed) return;
      if (result.isSuccess && result.data != null) {
        final bool isFirstLoad = calendar.value == null;
        calendar.value = result.data;
        if (isFirstLoad) {
          final StreakCalendar loaded = result.data!;
          selectDay(
            loaded.isLost ? loaded.missedDay ?? loaded.today : loaded.today,
          );
        }
      } else {
        errorMessage.value = result.error ?? '';
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Returns whether the lost streak came back.
  Future<bool> restoreStreak(StreakRestoreOfferModel offer) async {
    if (_isRestoring) return false;
    _isRestoring = true;
    try {
      final ApiResult<bool> result = await ApiErrorHandler.call<bool>(() async {
        await _apiService.restoreStreak(
          freezeCount: offer.requiredFreezes,
          today: _clock(),
        );
        return true;
      });
      if (isClosed) return result.isSuccess;
      // Also after a refusal, because the cost may have changed.
      await load();
      if (result.isSuccess && calendar.value != null) {
        selectDay(calendar.value!.today);
      }
      return result.isSuccess;
    } finally {
      _isRestoring = false;
    }
  }

  bool canSelect(DateTime day) => !day.isAfter(calendar.value!.today);

  void selectDay(DateTime day) {
    if (!canSelect(day)) return;
    selectedDay.value = day;
    month.value = _monthOf(day);
  }

  void moveDay(int step) =>
      selectDay(StreakCalendar.addDays(selectedDay.value, step));

  void moveMonth(int step) =>
      month.value = DateTime(month.value.year, month.value.month + step);

  void pickYear(int year) => month.value = DateTime(year, month.value.month);

  void pickMonth(int value) {
    month.value = DateTime(month.value.year, value);
    isPickingMonth.value = false;
  }
}
