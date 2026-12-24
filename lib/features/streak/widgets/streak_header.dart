import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../streak_models.dart';
import 'streak_style.dart';

class StreakTopBar extends StatelessWidget {
  const StreakTopBar({required this.calendar, super.key});

  final StreakCalendar? calendar;

  @override
  Widget build(BuildContext context) {
    final int freezes = calendar?.freezeCount ?? 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 14.w, 16.w, 5.w),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 44.w,
            child: RedesignSurface(
              radius: 22,
              borderWidth: 2,
              borderColor: RedesignColors.edge,
              edgeColor: RedesignColors.edge,
              edgeHeight: 3,
              color: Colors.white,
              onTap: () => Get.back<void>(),
              semanticLabel: MaterialLocalizations.of(
                context,
              ).backButtonTooltip,
              child: SizedBox(
                height: 40.w,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20.w,
                  color: RedesignColors.text,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              (calendar?.isLost ?? false)
                  ? 'ds_missed_title'.tr
                  : 'hr_daily_streak'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22.sp,
                letterSpacing: -0.6,
                fontWeight: FontWeight.w800,
                color: RedesignColors.text,
              ),
            ),
          ),
          if (calendar != null) ...<Widget>[
            SizedBox(width: 8.w),
            StreakPill(
              label: freezes == 1
                  ? 'ds_freeze_one'.tr
                  : streakCount('ds_freezes', freezes),
              icon: Icons.ac_unit_rounded,
              color: StreakColors.pale,
              borderColor: StreakColors.paleEdge,
              textColor: StreakColors.dark,
            ),
          ],
        ],
      ),
    );
  }
}

class StreakSummaryCard extends StatelessWidget {
  const StreakSummaryCard({
    required this.calendar,
    required this.totalXp,
    required this.goalCount,
    super.key,
  });

  final StreakCalendar calendar;
  final int totalXp;
  final int goalCount;

  @override
  Widget build(BuildContext context) {
    final bool isLost = calendar.isLost;
    const Color lostText = Color(0xFFFECACA);

    return RedesignSurface(
      radius: 32,
      borderWidth: 2,
      borderColor: isLost ? const Color(0xFF575D53) : const Color(0xFFFB7A2B),
      edgeColor: isLost ? const Color(0xFF1A1C19) : StreakColors.dark,
      color: isLost ? const Color(0xFF2E3030) : null,
      gradient: isLost
          ? null
          : const LinearGradient(
              colors: <Color>[
                StreakColors.main,
                Color(0xFFEA580C),
                StreakColors.main,
              ],
            ),
      glow: isLost
          ? Colors.black.withValues(alpha: 0.08)
          : const Color(0xFFEA580C).withValues(alpha: 0.14),
      padding: EdgeInsets.fromLTRB(16.w, 14.w, 16.w, 14.w),
      child: Row(
        children: <Widget>[
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isLost ? 28.w : 18.w),
              color: Colors.white.withValues(alpha: isLost ? 0.1 : 0.2),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 32.w,
                  color: isLost ? const Color(0xFF8B8D8B) : Colors.white,
                ),
                if (isLost)
                  Transform.rotate(
                    angle: 0.785,
                    child: Container(
                      width: 32.w,
                      height: 2.w,
                      color: const Color(0xFFFCA5A5),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    streakDays('hr_days', calendar.currentDays),
                    style: TextStyle(
                      fontSize: 32.sp,
                      height: 1.2,
                      letterSpacing: -1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (isLost)
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.error_outline_rounded,
                        size: 15.w,
                        color: lostText,
                      ),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          'hr_streak_lost'.tr,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: lostText,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    streakDays('ds_personal_best', calendar.longestDays),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.4,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              StreakPill(
                label: streakCount('hr_xp', totalXp),
                color: isLost ? const Color(0xFF4E5050) : Colors.white,
                textColor: isLost ? Colors.white : StreakColors.dark,
              ),
              SizedBox(height: 6.w),
              Text(
                streakCount('ds_goal', goalCount),
                style: TextStyle(
                  fontSize: 10.sp,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
