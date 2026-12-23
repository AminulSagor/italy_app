import '../models/home_models.dart';

enum HomeStreakDayState { done, doneToday, missed, inactive, upcoming }

class HomeStreakDay {
  const HomeStreakDay({required this.label, required this.state});

  final String label;
  final HomeStreakDayState state;
}

/// Turns the dashboard response into the seven markers on the streak card.
class HomeStreakWeek {
  const HomeStreakWeek({
    required this.days,
    required this.isLost,
    required this.goalCount,
  });

  final List<HomeStreakDay> days;

  /// True only for a learner who had a streak before. A new learner with zero
  /// days has not lost anything.
  final bool isLost;
  final int goalCount;

  factory HomeStreakWeek.fromDashboard(
    HomeDashboardModel data, {
    required DateTime now,
  }) {
    final DateTime today = _dateOnly(now);
    final bool isLost =
        data.streakDays == 0 && (data.longestStreakDays ?? 0) > 0;

    final List<(DateTime, HomeActivityModel)> week =
        <(DateTime, HomeActivityModel)>[
          for (final HomeActivityModel day in data.overview.days)
            if (DateTime.tryParse(day.date) case final DateTime date)
              (_dateOnly(date), day),
        ];

    final bool learnedToday = week.any(
      ((DateTime, HomeActivityModel) item) =>
          item.$1 == today && item.$2.durationSeconds > 0,
    );
    final DateTime? reportedLastDay = DateTime.tryParse(
      data.lastStreakDate ?? '',
    );
    final DateTime lastStreakDay = reportedLastDay != null
        ? _dateOnly(reportedLastDay)
        : learnedToday
        ? today
        : DateTime(today.year, today.month, today.day - 1);
    final DateTime firstStreakDay = DateTime(
      lastStreakDay.year,
      lastStreakDay.month,
      lastStreakDay.day - data.streakDays + 1,
    );

    bool isDone((DateTime, HomeActivityModel) item) {
      final bool isInStreak =
          data.streakDays > 0 &&
          !item.$1.isBefore(firstStreakDay) &&
          !item.$1.isAfter(lastStreakDay);
      return !item.$1.isAfter(today) &&
          (isInStreak || item.$2.durationSeconds > 0);
    }

    DateTime? missedDay;
    if (isLost) {
      for (final (DateTime, HomeActivityModel) item in week) {
        if (item.$1.isBefore(today) && !isDone(item)) missedDay = item.$1;
      }
    }

    return HomeStreakWeek(
      isLost: isLost,
      goalCount: isLost ? 0 : week.where(isDone).length,
      days: <HomeStreakDay>[
        for (final (DateTime, HomeActivityModel) item in week)
          HomeStreakDay(
            label: item.$2.dayLabel,
            state: isDone(item)
                ? item.$1 == today
                      ? HomeStreakDayState.doneToday
                      : HomeStreakDayState.done
                : item.$1 == missedDay
                ? HomeStreakDayState.missed
                : item.$1.isBefore(today)
                ? HomeStreakDayState.inactive
                : HomeStreakDayState.upcoming,
          ),
      ],
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
