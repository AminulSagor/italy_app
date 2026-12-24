import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../job_sentences/_widgets/job_redesign_widgets.dart';

class SurvivalPageLoading extends StatelessWidget {
  const SurvivalPageLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 90.w),
      child: const Center(
        child: CircularProgressIndicator(color: JobRedesignColors.green),
      ),
    );
  }
}

class SurvivalPageMessage extends StatelessWidget {
  const SurvivalPageMessage({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 70.w),
      child: Column(
        children: <Widget>[
          Text(
            message,
            textAlign: TextAlign.center,
            style: jobRedesignText(14, color: JobRedesignColors.mutedText),
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text('retry'.tr),
            ),
        ],
      ),
    );
  }
}
