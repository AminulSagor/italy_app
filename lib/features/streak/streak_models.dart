import '../practice_hub/models/daily_challenge_models.dart';

enum StreakDayState { active, today, frozen, missed, rest, upcoming }

class StreakHistoryItem {
  const StreakHistoryItem({required this.xp, this.title, this.source = ''});

  final int xp;

  /// Null when the row should be labelled by its XP [source].
  final String? title;
  final String source;
}

class StreakHistoryDay {
  const StreakHistoryDay({
    required this.isActive,
    this.xp,
    this.items = const <StreakHistoryItem>[],
  });

  final bool isActive;

  /// Null when the server has not reported the XP of this day.
  final int? xp;
  final List<StreakHistoryItem> items;

  factory StreakHistoryDay.fromJson(Map<String, dynamic> json) {
    final dynamic items = json['items'];
    return StreakHistoryDay(
      isActive: json['isActive'] == true,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      items: <StreakHistoryItem>[
        if (items is List)
          for (final Map<dynamic, dynamic> item in items.whereType<Map>())
            StreakHistoryItem(
              title: item['title']?.toString(),
              source: item['source']?.toString() ?? '',
              xp: (item['xp'] as num?)?.toInt() ?? 0,
            ),
      ],
    );
  }
}

/// Works out what each calendar day means for the learner's streak.
class StreakCalendar {
  StreakCalendar({
    required DailyChallengeStreakModel streak,
    required DateTime now,
    Map<DateTime, StreakHistoryDay>? history,
    this.totalXp = 0,
    this.completedToday = const <StreakHistoryItem>[],
    this.restoreOffer,
  }) : _streak = streak,
       today = dateOnly(now),
       _history = history;

  final DailyChallengeStreakModel _streak;
  final DateTime today;
  final int totalXp;

  /// Shown for today when the server cannot list past days.
  final List<StreakHistoryItem> completedToday;

  /// Null when no lost streak can be restored.
  final StreakRestoreOfferModel? restoreOffer;

  /// Null when the server does not offer past days yet.
  final Map<DateTime, StreakHistoryDay>? _history;

  static const List<int> milestones = <int>[7, 14, 21, 30];

  int get currentDays => _streak.currentDays;
  int get longestDays => _streak.longestDays;
  int get freezeCount => _streak.streakFreezeCount;
  bool get isLost => currentDays == 0 && longestDays > 0;

  StreakHistoryDay? dayFor(DateTime date) => _history?[dateOnly(date)];

  List<StreakHistoryItem> itemsFor(DateTime date) =>
      dayFor(date)?.items ??
      (_history == null && dateOnly(date) == today
          ? completedToday
          : const <StreakHistoryItem>[]);

  /// Null when the XP of this day is unknown.
  int? xpFor(DateTime date) => _history == null ? null : dayFor(date)?.xp ?? 0;

  late final DateTime? _lastStreakDay = switch (DateTime.tryParse(
    _streak.lastActivityDate ?? '',
  )) {
    final DateTime date when currentDays > 0 => dateOnly(date),
    _ => null,
  };

  late final DateTime? _firstStreakDay = _lastStreakDay == null
      ? null
      : addDays(_lastStreakDay, 1 - currentDays);

  /// The first day that was missed after the last streak.
  late final DateTime? missedDay = _findMissedDay();

  DateTime? _findMissedDay() {
    final int missedDays = restoreOffer?.missedDays ?? 0;
    if (missedDays > 0) {
      // Days learned after the loss follow the missed days.
      return addDays(_firstStreakDay ?? today, -missedDays);
    }
    if (!isLost) return null;
    DateTime? lastActive;
    for (final MapEntry<DateTime, StreakHistoryDay> entry
        in (_history ?? const <DateTime, StreakHistoryDay>{}).entries) {
      if (entry.value.isActive &&
          (lastActive == null || entry.key.isAfter(lastActive))) {
        lastActive = entry.key;
      }
    }
    if (lastActive == null) return null;
    final DateTime next = addDays(lastActive, 1);
    return next.isBefore(today) ? next : null;
  }

  bool _isMissed(DateTime date) =>
      missedDay != null &&
      !date.isBefore(missedDay!) &&
      date.isBefore(addDays(missedDay!, restoreOffer?.missedDays ?? 1));

  /// Length of the streak that ended on [missedDay].
  late final int previousStreakDays = _countPreviousStreak();

  int _countPreviousStreak() {
    if (restoreOffer != null) return restoreOffer!.lostStreakDays;
    if (missedDay == null) return 0;
    int count = 0;
    while (dayFor(addDays(missedDay!, -1 - count))?.isActive ?? false) {
      count++;
    }
    return count;
  }

  StreakDayState stateOf(DateTime value) {
    final DateTime date = dateOnly(value);
    if (date.isAfter(today)) return StreakDayState.upcoming;
    if (_isMissed(date)) return StreakDayState.missed;

    final bool hasActivity = dayFor(date)?.isActive ?? false;
    if (streakDayNumber(date) != null) {
      if (date == today) return StreakDayState.today;
      // The streak continued over a day without activity: it was protected.
      return _history == null || hasActivity
          ? StreakDayState.active
          : StreakDayState.frozen;
    }
    if (!hasActivity) return StreakDayState.rest;
    return date == today ? StreakDayState.today : StreakDayState.active;
  }

  /// Position of [value] in the current streak, or null outside it.
  int? streakDayNumber(DateTime value) {
    final DateTime date = dateOnly(value);
    if (_firstStreakDay == null ||
        date.isBefore(_firstStreakDay) ||
        date.isAfter(_lastStreakDay!)) {
      return null;
    }
    return daysBetween(_firstStreakDay, date) + 1;
  }

  int activeDaysIn(DateTime month) {
    int count = 0;
    for (int day = 1; day <= daysInMonth(month); day++) {
      final StreakDayState state = stateOf(
        DateTime(month.year, month.month, day),
      );
      if (state == StreakDayState.active || state == StreakDayState.today) {
        count++;
      }
    }
    return count;
  }

  int missedDaysIn(DateTime month) {
    int count = 0;
    for (int day = 1; day <= daysInMonth(month); day++) {
      if (_isMissed(DateTime(month.year, month.month, day))) count++;
    }
    return count;
  }

  /// Highest milestone of the streak that is running or was just lost.
  int get reachedMilestone {
    final int days = isLost ? previousStreakDays : currentDays;
    return milestones.lastWhere((int value) => value <= days, orElse: () => 0);
  }

  // Dates are built from their parts because adding a Duration can land on a
  // different day when daylight saving time changes.
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime addDays(DateTime value, int days) =>
      DateTime(value.year, value.month, value.day + days);

  static int daysInMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  static int daysBetween(DateTime first, DateTime second) => DateTime.utc(
    second.year,
    second.month,
    second.day,
  ).difference(DateTime.utc(first.year, first.month, first.day)).inDays;
}
