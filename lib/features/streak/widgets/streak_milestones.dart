import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../streak_models.dart';
import 'streak_style.dart';

class StreakMilestones extends StatelessWidget {
  const StreakMilestones({required this.calendar, super.key});

  final StreakCalendar calendar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final int days in StreakCalendar.milestones) ...<Widget>[
          if (days != StreakCalendar.milestones.first) SizedBox(width: 12.w),
          Expanded(child: _tile(days)),
        ],
      ],
    );
  }

  Widget _tile(int days) {
    final int reached = calendar.reachedMilestone;
    // Losing a streak also gives up its latest milestone.
    final bool isCurrent = days == reached && !calendar.isLost;
    final bool isEarned = days < reached;
    final Color color = isCurrent
        ? Colors.white
        : isEarned
        ? RedesignColors.text
        : const Color(0xFF6B7066);

    return RedesignSurface(
      radius: 22,
      borderWidth: 2,
      borderColor: isCurrent
          ? StreakColors.dark
          : isEarned
          ? const Color(0xFFFB923C)
          : StreakColors.greyEdge,
      edgeColor: isCurrent
          ? StreakColors.dark
          : isEarned
          ? const Color(0xFFFB923C)
          : StreakColors.greyEdge,
      edgeHeight: isCurrent ? 3 : 0.5,
      color: isEarned ? StreakColors.pale : StreakColors.grey,
      gradient: isCurrent
          ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[StreakColors.main, Color(0xFFEA580C)],
            )
          : null,
      padding: EdgeInsets.symmetric(vertical: 9.w, horizontal: 4.w),
      child: Column(
        children: <Widget>[
          Icon(
            isCurrent
                ? Icons.local_fire_department_rounded
                : isEarned
                ? Icons.workspace_premium_outlined
                : Icons.lock_outline_rounded,
            size: 23.w,
            color: isEarned ? StreakColors.main : color,
          ),
          SizedBox(height: 3.w),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              streakCount('ds_milestone', days),
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
