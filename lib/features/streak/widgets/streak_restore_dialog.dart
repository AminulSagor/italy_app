import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../../practice_hub/models/daily_challenge_models.dart';
import '../streak_models.dart';
import 'streak_style.dart';

/// Returns true when the learner chooses to use or buy the Streak Freezes.
/// Needs a calendar with a [StreakCalendar.restoreOffer] and a missed day.
Future<bool?> showStreakRestoreDialog(StreakCalendar calendar) =>
    Get.dialog<bool>(
      StreakRestoreDialog(calendar: calendar),
      barrierColor: Colors.black.withValues(alpha: 0.45),
    );

class StreakRestoreDialog extends StatelessWidget {
  const StreakRestoreDialog({required this.calendar, super.key});

  final StreakCalendar calendar;

  StreakRestoreOfferModel get _offer => calendar.restoreOffer!;

  @override
  Widget build(BuildContext context) {
    final DateTime missedDay = calendar.missedDay!;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: RedesignSurface(
            radius: 28,
            borderWidth: 2,
            borderColor: StreakColors.paleEdge,
            edgeColor: StreakColors.paleEdge,
            edgeHeight: 6,
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _header(context),
                SizedBox(height: 14.w),
                _message(),
                SizedBox(height: 14.w),
                _missedDay(missedDay),
                SizedBox(height: 18.w),
                StreakPrimaryButton(
                  label: _offer.freezesToBuy > 0
                      ? streakCount('ds_buy_freezes', _offer.freezesToBuy)
                      : _offer.requiredFreezes > 0
                      ? 'ds_use_freeze'.tr
                      : 'ds_restore_title'.tr,
                  onTap: () => Get.back<bool>(result: true),
                ),
                SizedBox(height: 4.w),
                _notNow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      CircleAvatar(
        radius: 22.w,
        backgroundColor: const Color(0xFFFFEDD5),
        child: Icon(
          Icons.ac_unit_rounded,
          size: 24.w,
          color: StreakColors.main,
        ),
      ),
      SizedBox(width: 10.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'ds_restore_title'.tr,
              style: TextStyle(
                fontSize: 17.sp,
                height: 1.4,
                letterSpacing: -0.3,
                fontWeight: FontWeight.w700,
                color: RedesignColors.text,
              ),
            ),
            Text(
              streakCount('ds_available', calendar.freezeCount),
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: StreakColors.main,
              ),
            ),
          ],
        ),
      ),
      StreakRoundButton(
        icon: Icons.close_rounded,
        color: StreakColors.grey,
        semanticLabel: MaterialLocalizations.of(context).closeButtonTooltip,
        onTap: () => Get.back<bool>(),
      ),
    ],
  );

  Widget _message() => Text.rich(
    TextSpan(
      children: <TextSpan>[
        for (final (int index, String part)
            in 'ds_restore_body'
                .trParams(<String, String>{
                  'missed': '${_offer.missedDays}',
                  'needed': '${_offer.requiredFreezes}',
                  'days': '${_offer.restoredStreakDays}',
                })
                .split('|')
                .indexed)
          TextSpan(
            text: part,
            style: switch (index) {
              1 => const TextStyle(color: RedesignColors.text),
              3 => const TextStyle(color: StreakColors.main),
              _ => null,
            },
          ),
      ],
    ),
    style: TextStyle(
      fontSize: 14.sp,
      height: 1.6,
      color: RedesignColors.mutedText,
    ),
  );

  Widget _missedDay(DateTime day) => Container(
    padding: EdgeInsets.all(8.w),
    decoration: BoxDecoration(
      color: StreakColors.grey,
      borderRadius: BorderRadius.circular(28.w),
      border: Border.all(color: StreakColors.greyEdge),
    ),
    child: Row(
      children: <Widget>[
        Badge(
          backgroundColor: const Color(0xFFDC2626),
          label: const Text('!'),
          child: Container(
            width: 44.w,
            height: 44.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10.w),
              border: Border.all(color: const Color(0xFFF87171), width: 2.w),
            ),
            child: Text(
              '${day.day}',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: StreakColors.missed,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _offer.missedDays == 1
                    ? streakDate('EEEE, MMM d', day)
                    : '${streakDate('MMM d', day)} – ${streakDate('MMM d', StreakCalendar.addDays(day, _offer.missedDays - 1))}',
                style: TextStyle(
                  fontSize: 14.5.sp,
                  height: 1.35,
                  letterSpacing: -0.2,
                  fontWeight: FontWeight.w700,
                  color: RedesignColors.text,
                ),
              ),
              Text(
                '${'ds_missed_lesson'.tr} · ${streakCount('hr_xp', 0)}',
                style: TextStyle(
                  fontSize: 11.sp,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                  color: StreakColors.missed,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 6.w),
        StreakPill(
          label: _offer.requiredFreezes == 1
              ? 'ds_freeze_one'.tr
              : streakCount('ds_freezes', _offer.requiredFreezes),
          icon: Icons.ac_unit_rounded,
          color: const Color(0xFFFEF3C7),
          borderColor: const Color(0xFFFBBF24),
          textColor: StreakColors.dark,
        ),
      ],
    ),
  );

  Widget _notNow() => Material(
    color: StreakColors.grey,
    shape: const StadiumBorder(side: BorderSide(color: StreakColors.greyEdge)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Get.back<bool>(),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 9.w),
        child: Text(
          'ds_not_now'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5.sp,
            height: 1.5,
            fontWeight: FontWeight.w700,
            color: RedesignColors.mutedText,
          ),
        ),
      ),
    ),
  );
}
