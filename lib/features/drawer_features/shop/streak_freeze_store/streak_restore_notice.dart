import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_font.dart';
import '../shop_controller.dart';

/// Tells the learner how many freezes a lost streak still needs. Empty when
/// the shop was not opened to restore a streak.
class StreakRestoreNotice extends GetView<ShopController> {
  const StreakRestoreNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int needed = controller.streakFreezesStillNeeded;
      if (needed == 0) return const SizedBox.shrink();

      final int units = controller.streakPurchaseUnits(
        controller.selectedStreakPackage,
      );
      // A Google Play discount can only be used for one unit.
      final bool mustChooseQuantity =
          Platform.isAndroid && units > 1 && !controller.isCouponApplied.value;

      return Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: 14.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.blockSuccessBlueText),
        ),
        child: Text(
          <String>[
            'ds_still_needed'.trParams(<String, String>{'count': '$needed'}),
            if (mustChooseQuantity)
              'ds_choose_quantity'.trParams(<String, String>{
                'count': '$units',
              }),
          ].join('\n'),
          style: TextStyle(
            fontSize: AppFont.font14.sp,
            fontWeight: FontWeight.w700,
            height: 1.4,
            color: AppColors.headerText,
          ),
        ),
      );
    });
  }
}
