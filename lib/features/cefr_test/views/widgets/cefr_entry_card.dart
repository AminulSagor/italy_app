import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../../cefr_style.dart';
import 'cefr_common.dart';

/// Practice Hub banner that opens the CEFR Level Test screens.
class CefrEntryCard extends StatelessWidget {
  const CefrEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: () => Get.toNamed<void>(AppRoutes.cefrTest),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: plChunky(
          fill: Colors.white,
          border: PlColors.paleGreenBorder,
          shadow: PlColors.paleGreenBorder,
          radius: 24,
          depth: 5,
        ),
        child: Row(
          children: <Widget>[
            const CefrYellowBadge(size: 50),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'CEFR LEVEL TEST',
                    style: PlText.label(color: PlColors.darkGreen, size: 9),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Discover your Italian level',
                    style: PlText.title(size: 16),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'AI speaking + 30 questions · 8–10 mins',
                    style: PlText.caption(size: 11),
                  ),
                ],
              ),
            ),
            Container(
              width: 34.w,
              height: 34.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PlColors.darkGreen,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18.sp,
                color: PlColors.lime,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
