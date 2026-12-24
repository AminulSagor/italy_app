import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'redesign_surface.dart';

/// Placeholder for a designed feature whose screen is not built yet.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RedesignColors.background,
      appBar: AppBar(
        backgroundColor: RedesignColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: RedesignColors.darkGreen),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: RedesignColors.text,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Text(
            'hr_coming_soon'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              height: 1.4,
              fontWeight: FontWeight.w700,
              color: RedesignColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}
