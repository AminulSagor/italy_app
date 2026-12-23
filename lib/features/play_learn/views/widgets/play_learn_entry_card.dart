import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../routes/app_routes.dart';
import '../../data/play_learn_dummy_data.dart';
import '../../play_learn_style.dart';
import 'pl_common.dart';

/// Practice Hub banner that opens the Play & Learn milestone map.
class PlayLearnEntryCard extends StatelessWidget {
  const PlayLearnEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: () => Get.toNamed<void>(AppRoutes.playLearn),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: plChunky(
          fill: PlColors.darkGreen,
          border: PlColors.darkGreenShadow,
          shadow: PlColors.darkGreenShadow,
          radius: 24,
          depth: 5,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 52.w,
              height: 52.w,
              decoration: plChunky(
                fill: PlColors.lime,
                border: PlColors.limeShadow,
                shadow: PlColors.darkGreenShadow,
                radius: 16,
              ),
              child: Icon(
                Icons.sports_esports_rounded,
                size: 28.sp,
                color: PlColors.darkGreen,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'PLAY & LEARN',
                    style: PlText.label(color: PlColors.lime, size: 9),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Italy Journey',
                    style: PlText.title(color: Colors.white, size: 17),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    PlayLearnDummyData.activeMilestoneShortTitle,
                    style: PlText.caption(color: PlColors.limeSoft, size: 11),
                  ),
                ],
              ),
            ),
            Container(
              width: 34.w,
              height: 34.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PlColors.lime,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 20.sp,
                color: PlColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
