import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/redesign_surface.dart';
import '../home_streak_week.dart';

class HomeStreakCard extends StatelessWidget {
  const HomeStreakCard({
    required this.week,
    required this.streakDays,
    required this.onTap,
    this.totalXp,
    super.key,
  });

  final HomeStreakWeek week;
  final int streakDays;
  final int? totalXp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLost = week.isLost;
    final String title = isLost
        ? 'hr_days'.trParams(<String, String>{'count': '0'})
        : streakDays == 0
        ? 'hr_start_streak'.tr
        : 'hr_day_streak'.trParams(<String, String>{'count': '$streakDays'});

    return RedesignSurface(
      onTap: onTap,
      radius: 32,
      borderWidth: 2,
      borderColor: isLost ? const Color(0xFF575D53) : const Color(0xFFFB8831),
      edgeColor: isLost ? const Color(0xFF1A1C19) : const Color(0xFFC2410C),
      color: isLost ? const Color(0xFF2E3030) : null,
      gradient: isLost
          ? null
          : const LinearGradient(
              colors: <Color>[
                Color(0xFFEA580C),
                Color(0xFFF97316),
                Color(0xFFF59E0B),
              ],
            ),
      glow: isLost
          ? Colors.black.withValues(alpha: 0.08)
          : const Color(0xFFEA580C).withValues(alpha: 0.14),
      padding: EdgeInsets.fromLTRB(24.w, 24.w, 24.w, 21.w),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLost ? const Color(0xFF424444) : Colors.white,
                  border: isLost
                      ? Border.all(color: const Color(0xFF575959))
                      : null,
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: 27.w,
                  color: isLost
                      ? const Color(0xFF8B8D8B)
                      : const Color(0xFFC2410C),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20.sp,
                        height: 1.25,
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    if (isLost)
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: 15.w,
                            color: const Color(0xFFFECACA),
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text(
                              'hr_streak_lost'.tr,
                              style: TextStyle(
                                fontSize: 12.sp,
                                letterSpacing: 0.3,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFECACA),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (totalXp != null) ...<Widget>[
                SizedBox(width: 8.w),
                Container(
                  constraints: BoxConstraints(minHeight: 30.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.w,
                  ),
                  decoration: BoxDecoration(
                    color: isLost
                        ? const Color(0xFF4E5050)
                        : const Color(0xFFDE690E),
                    borderRadius: BorderRadius.circular(100.w),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    'hr_xp'.trParams(<String, String>{'count': '$totalXp'}),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.35,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (week.days.isNotEmpty) ...<Widget>[
            SizedBox(height: 18.w),
            Row(
              children: <Widget>[
                for (final HomeStreakDay day in week.days)
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        SizedBox(
                          height: 36.w,
                          child: Center(
                            child: _DayMarker(state: day.state, isLost: isLost),
                          ),
                        ),
                        SizedBox(height: 3.w),
                        Text(
                          day.label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10.sp,
                            height: 1.4,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DayMarker extends StatelessWidget {
  const _DayMarker({required this.state, required this.isLost});

  final HomeStreakDayState state;
  final bool isLost;

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted =
        state == HomeStreakDayState.doneToday ||
        state == HomeStreakDayState.missed;
    final bool isFilled = state == HomeStreakDayState.done && !isLost;

    final (IconData icon, Color fill, Color iconColor) = switch (state) {
      HomeStreakDayState.done when isLost => (
        Icons.check_rounded,
        const Color(0xFF575959),
        Colors.white,
      ),
      HomeStreakDayState.done => (
        Icons.check_rounded,
        Colors.white,
        const Color(0xFFEA580C),
      ),
      HomeStreakDayState.doneToday => (
        Icons.local_fire_department_rounded,
        const Color(0xFFFEF3C7),
        const Color(0xFFC2410C),
      ),
      HomeStreakDayState.missed => (
        Icons.priority_high_rounded,
        const Color(0xFFDC2626),
        Colors.white,
      ),
      HomeStreakDayState.inactive => (
        Icons.remove_rounded,
        isLost ? const Color(0xFF424444) : const Color(0xFFDE690E),
        Colors.white,
      ),
      HomeStreakDayState.upcoming => (
        Icons.schedule_rounded,
        isLost ? const Color(0xFF424444) : const Color(0xFFDE690E),
        Colors.white,
      ),
    };

    return Container(
      width: (isHighlighted ? 36 : 32).w,
      height: (isHighlighted ? 36 : 32).w,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: isFilled
            ? null
            : Border.all(
                color: switch (state) {
                  HomeStreakDayState.doneToday => Colors.white,
                  HomeStreakDayState.missed => const Color(0xFFFECACA),
                  HomeStreakDayState.done => const Color(0xFF575959),
                  _ => Colors.white.withValues(alpha: 0.3),
                },
                width: (isHighlighted ? 2 : 1).w,
              ),
      ),
      child: Icon(icon, size: 17.w, color: iconColor),
    );
  }
}
