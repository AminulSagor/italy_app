import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../streak_models.dart';
import 'streak_style.dart';

class StreakDayBreakdown extends StatelessWidget {
  const StreakDayBreakdown({
    required this.calendar,
    required this.day,
    required this.onPractice,
    required this.onActivateFreeze,
    super.key,
  });

  final StreakCalendar calendar;
  final DateTime day;
  final VoidCallback onPractice;
  final VoidCallback onActivateFreeze;

  @override
  Widget build(BuildContext context) {
    final StreakDayState state = calendar.stateOf(day);
    final bool isMissed = state == StreakDayState.missed;
    final bool isRest = state == StreakDayState.rest;
    final bool isStreak =
        state == StreakDayState.active || state == StreakDayState.today;
    final int? xp = calendar.xpFor(day);
    final List<StreakHistoryItem> items = calendar.itemsFor(day);
    final int? number = calendar.streakDayNumber(day);

    final String status = switch (state) {
      StreakDayState.missed =>
        '${'ds_missed_lesson'.tr} · ${'hr_streak_lost'.tr}',
      StreakDayState.frozen => 'ds_protected'.tr,
      StreakDayState.today || StreakDayState.active => <String>[
        'ds_active_streak'.tr,
        if (number != null)
          streakCount(
            state == StreakDayState.today ? 'ds_today_day' : 'ds_day',
            number,
          ),
      ].join(' · '),
      _ => 'ds_rest_day'.tr,
    };

    final (IconData icon, Color iconColor, Color iconFill) = switch (state) {
      StreakDayState.missed => (
        Icons.warning_rounded,
        StreakColors.missed,
        StreakColors.missedPale,
      ),
      StreakDayState.frozen => (
        Icons.ac_unit_rounded,
        StreakColors.main,
        const Color(0xFFFEF3C7),
      ),
      StreakDayState.today || StreakDayState.active => (
        Icons.local_fire_department_rounded,
        StreakColors.main,
        const Color(0xFFFFEDD5),
      ),
      _ => (
        Icons.watch_later_rounded,
        RedesignColors.mutedText,
        const Color(0xFFEEEEEE),
      ),
    };
    final Color edge = isMissed
        ? const Color(0xFFF0B4B4)
        : StreakColors.paleEdge;

    return RedesignSurface(
      radius: 28,
      borderWidth: 2,
      borderColor: edge,
      edgeColor: isMissed ? const Color(0xFFDADADA) : edge,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 20.w,
                backgroundColor: iconFill,
                child: Icon(icon, size: 20.w, color: iconColor),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      streakDate('EEEE, MMM d', day),
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 1.35,
                        letterSpacing: -0.2,
                        fontWeight: FontWeight.w700,
                        color: RedesignColors.text,
                      ),
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 1.4,
                        fontWeight: isRest ? FontWeight.w400 : FontWeight.w700,
                        color: isMissed
                            ? StreakColors.missed
                            : isRest
                            ? RedesignColors.mutedText
                            : StreakColors.main,
                      ),
                    ),
                  ],
                ),
              ),
              if (xp != null) ...<Widget>[
                SizedBox(width: 8.w),
                StreakPill(
                  label: '${xp > 0 ? '+' : ''}${streakCount('hr_xp', xp)}',
                  color: xp > 0 ? StreakColors.main : const Color(0xFFEEEEEE),
                  textColor: xp > 0 ? Colors.white : RedesignColors.mutedText,
                ),
              ],
            ],
          ),
          if (isStreak)
            for (final StreakHistoryItem item in items) _itemRow(item),
          if (isRest) _practiceRow(),
          if (isMissed) ...<Widget>[
            SizedBox(height: 12.w),
            _missedMessage(),
            if (calendar.restoreOffer != null) ...<Widget>[
              SizedBox(height: 8.w),
              StreakPrimaryButton(
                label: 'ds_activate'.tr,
                onTap: onActivateFreeze,
                trailing: StreakPill(
                  label: streakCount('ds_left', calendar.freezeCount),
                  color: StreakColors.pale,
                  textColor: StreakColors.dark,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _itemRow(StreakHistoryItem item) => Container(
    margin: EdgeInsets.only(top: 8.w),
    padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 8.w),
    decoration: BoxDecoration(
      color: StreakColors.pale,
      borderRadius: BorderRadius.circular(9.w),
      border: Border.all(color: StreakColors.paleEdge),
    ),
    child: Row(
      children: <Widget>[
        Icon(Icons.check_circle_rounded, size: 18.w, color: StreakColors.main),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            item.title ??
                switch (item.source) {
                  'quiz_session' => 'ds_quiz'.tr,
                  'final_exam' => 'ds_exam'.tr,
                  'lesson_completion' => 'ds_lesson'.tr,
                  'daily_challenge' => 'ds_challenge'.tr,
                  _ => 'ds_bonus'.tr,
                },
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.4,
              color: RedesignColors.text,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          '${item.xp >= 0 ? '+' : ''}${streakCount('hr_xp', item.xp)}',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: StreakColors.main,
          ),
        ),
      ],
    ),
  );

  Widget _practiceRow() => Padding(
    padding: EdgeInsets.only(top: 8.w),
    child: Material(
      color: StreakColors.grey,
      shape: const StadiumBorder(
        side: BorderSide(color: StreakColors.greyEdge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPractice,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.w),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'ds_lesson_for_xp'.tr,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.4,
                    color: RedesignColors.mutedText,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'ds_practice'.tr,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                  color: StreakColors.main,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _missedMessage() => Container(
    padding: EdgeInsets.fromLTRB(13.w, 10.w, 13.w, 10.w),
    decoration: BoxDecoration(
      color: const Color(0xFFFFEBEB),
      borderRadius: BorderRadius.circular(9.w),
      border: Border.all(color: const Color(0xFFF5B5B5)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.priority_high_rounded,
          size: 18.w,
          color: StreakColors.missed,
        ),
        SizedBox(width: 9.w),
        Expanded(
          child: Text(
            streakCount('ds_missed_body', calendar.previousStreakDays),
            style: TextStyle(
              fontSize: 13.5.sp,
              height: 1.45,
              color: RedesignColors.text,
            ),
          ),
        ),
      ],
    ),
  );
}
