import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/widgets/navbar_and_appbar_wrapper/navbar_and_appbar_wrapper_controller.dart';
import '../../core/widgets/redesign_surface.dart';
import '../../routes/app_routes.dart';
import '../home/controllers/home_controller.dart';
import '../home/models/home_models.dart';
import '../home/redesign/home_streak_week.dart';
import '../practice_hub/models/daily_challenge_models.dart';
import 'streak_controller.dart';
import 'streak_models.dart';
import 'widgets/streak_calendar_card.dart';
import 'widgets/streak_day_breakdown.dart';
import 'widgets/streak_header.dart';
import 'widgets/streak_milestones.dart';
import 'widgets/streak_restore_dialog.dart';
import 'widgets/streak_style.dart';

/// Daily Streak, or Streak Missed when the learner has lost a streak.
class StreakView extends GetView<StreakController> {
  const StreakView({super.key});

  Future<void> _activateFreeze(StreakCalendar calendar) async {
    final StreakController streak = controller;
    final StreakRestoreOfferModel offer = calendar.restoreOffer!;
    if (await showStreakRestoreDialog(calendar) != true) return;

    if (offer.freezesToBuy == 0) {
      if (await streak.restoreStreak(offer)) {
        await Get.find<HomeController>().reloadAfterProgressChange();
      }
      return;
    }

    await Get.toNamed<void>(
      AppRoutes.streakFreeze,
      arguments: offer.requiredFreezes,
    );
    // The learner can leave this page from the purchase screens.
    if (streak.isClosed) return;
    await streak.load();
    final StreakCalendar? updated = streak.calendar.value;
    if (!streak.isClosed && updated?.restoreOffer?.freezesToBuy == 0) {
      await _activateFreeze(updated!);
    }
  }

  void _openPractice() {
    Get.back<void>();
    Get.find<NavbarAndAppbarWrapperController>().onBottomNavTap(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RedesignColors.background,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final StreakCalendar? calendar = controller.calendar.value;
          return Column(
            children: <Widget>[
              StreakTopBar(calendar: calendar),
              Expanded(
                child: calendar == null
                    ? _loadingOrError()
                    : RefreshIndicator(
                        color: StreakColors.main,
                        onRefresh: controller.load,
                        child: _content(calendar),
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _loadingOrError() {
    final String error = controller.errorMessage.value;
    return Center(
      child: error.isEmpty
          ? const CircularProgressIndicator(color: StreakColors.main)
          : Padding(
              padding: EdgeInsets.all(32.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: RedesignColors.mutedText,
                    ),
                  ),
                  TextButton(
                    onPressed: () => unawaited(controller.load()),
                    child: Text('retry'.tr),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _content(StreakCalendar calendar) {
    // Home shows the same XP and weekly goal, so both read one source.
    final HomeDashboardModel dashboard =
        Get.find<HomeController>().dashboard.value;
    final DateTime selected = controller.selectedDay.value;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 36.w),
      children: <Widget>[
        StreakSummaryCard(
          calendar: calendar,
          totalXp: dashboard.totalXp ?? calendar.totalXp,
          goalCount: HomeStreakWeek.fromDashboard(
            dashboard,
            now: calendar.today,
          ).goalCount,
        ),
        SizedBox(height: 18.w),
        StreakSectionTitle(
          'ds_calendar'.tr,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.swipe_outlined, size: 16.w, color: StreakColors.main),
              SizedBox(width: 4.w),
              Text(
                'ds_swipe'.tr,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: RedesignColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 7.w),
        StreakCalendarCard(
          calendar: calendar,
          month: controller.month.value,
          selectedDay: selected,
          isPickingMonth: controller.isPickingMonth.value,
          onMoveMonth: controller.moveMonth,
          onTogglePicker: controller.isPickingMonth.toggle,
          onPickYear: controller.pickYear,
          onPickMonth: controller.pickMonth,
          onSelectDay: controller.selectDay,
        ),
        SizedBox(height: 20.w),
        StreakSectionTitle(
          'ds_breakdown'.tr,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              StreakRoundButton(
                icon: Icons.chevron_left_rounded,
                size: 32,
                onTap: () => controller.moveDay(-1),
              ),
              SizedBox(width: 6.w),
              StreakRoundButton(
                icon: Icons.chevron_right_rounded,
                size: 32,
                onTap: controller.canSelect(StreakCalendar.addDays(selected, 1))
                    ? () => controller.moveDay(1)
                    : null,
              ),
            ],
          ),
        ),
        SizedBox(height: 7.w),
        StreakDayBreakdown(
          calendar: calendar,
          day: selected,
          onPractice: _openPractice,
          onActivateFreeze: () => unawaited(_activateFreeze(calendar)),
        ),
        SizedBox(height: 20.w),
        StreakSectionTitle('ds_milestones'.tr),
        SizedBox(height: 7.w),
        StreakMilestones(calendar: calendar),
      ],
    );
  }
}
