import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/play_learn_controller.dart';
import '../models/play_learn_models.dart';
import '../play_learn_style.dart';
import 'widgets/pl_common.dart';

/// "Trail summary" shown after the last challenge of a skill trail.
class PlayLearnSummaryView extends GetView<PlayLearnController> {
  const PlayLearnSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final int total = controller.sessionChallenges.length;
    final int correct = controller.sessionCorrect;
    final int wrong = total - correct;
    final bool passed = controller.sessionPassed;
    final int need = controller.passMark;
    final List<PlChallengeResult> results = controller.results;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) controller.finishTrail();
      },
      child: Scaffold(
        backgroundColor: PlColors.background,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                child: Row(
                  children: <Widget>[
                    PlCircleButton(
                      icon: Icons.close_rounded,
                      onTap: controller.finishTrail,
                    ),
                    SizedBox(width: 10.w),
                    const Expanded(child: PlProgressBar(value: 1)),
                    SizedBox(width: 10.w),
                    PlPill(
                      '$total / $total',
                      icon: Icons.check_circle_rounded,
                      fill: PlColors.lime,
                      border: PlColors.limeShadow,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _banner(
                        passed: passed,
                        correct: correct,
                        total: total,
                        need: need,
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _countCard('CORRECT', correct, total, true),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _countCard('INCORRECT', wrong, total, false),
                          ),
                        ],
                      ),
                      SizedBox(height: 18.h),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Challenge Breakdown',
                                style: PlText.body(
                                  size: 14,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            passed
                                ? '$correct PASSED · $wrong TO REVIEW'
                                : '$wrong TO REVIEW',
                            style: PlText.label(
                              size: 9,
                              color: PlColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      for (final PlChallengeResult r in results) _row(r),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
                child: Column(
                  children: <Widget>[
                    if (passed)
                      PlButton(
                        label: 'Continue milestone trail',
                        uppercase: true,
                        style: PlButtonStyle.lime,
                        onTap: controller.finishTrail,
                      )
                    else
                      PlButton(
                        label: 'Redo milestone',
                        uppercase: true,
                        style: PlButtonStyle.danger,
                        leadingIcon: Icons.refresh_rounded,
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: PlColors.redShadow,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            'NOT PASSED',
                            style: PlText.label(color: Colors.white, size: 8),
                          ),
                        ),
                        onTap: controller.redoTrail,
                      ),
                    SizedBox(height: 10.h),
                    if (passed && wrong > 0)
                      PlButton(
                        label: 'Review $wrong mistake${wrong == 1 ? '' : 's'}',
                        uppercase: true,
                        style: PlButtonStyle.outline,
                        leadingIcon: Icons.refresh_rounded,
                        height: 44,
                        onTap: controller.reviewMistakes,
                      )
                    else if (!passed)
                      PlButton(
                        label: 'Back to milestone skill trail',
                        uppercase: true,
                        style: PlButtonStyle.outline,
                        icon: null,
                        height: 44,
                        onTap: controller.finishTrail,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner({
    required bool passed,
    required int correct,
    required int total,
    required int need,
  }) {
    final Color fill = passed ? PlColors.darkGreen : PlColors.red;
    final Color shadow = passed ? PlColors.darkGreenShadow : PlColors.redShadow;
    return PlCard(
      fill: fill,
      border: shadow,
      shadow: shadow,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                child: Icon(
                  passed ? Icons.check_circle_rounded : Icons.lock_rounded,
                  size: 17.sp,
                  color: passed ? PlColors.lime : Colors.white,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      passed ? 'Requirement Met' : 'Requirement Not Met',
                      style: PlText.title(color: Colors.white, size: 15),
                    ),
                    Text(
                      '$need of $total correct required',
                      style: PlText.caption(color: Colors.white70, size: 10),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: passed ? PlColors.lime : Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.bolt_rounded,
                      size: 13.sp,
                      color: PlColors.deepText,
                    ),
                    Text(
                      '+${controller.sessionXp} XP',
                      style: PlText.label(color: PlColors.deepText, size: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: <Widget>[
              for (int i = 0; i < total; i++) ...<Widget>[
                Expanded(
                  child: Container(
                    height: 6.h,
                    decoration: BoxDecoration(
                      color: i < correct
                          ? (passed ? PlColors.lime : Colors.white)
                          : (i == need - 1 && !passed
                                ? Colors.transparent
                                : Colors.white.withValues(alpha: 0.22)),
                      borderRadius: BorderRadius.circular(6.r),
                      border: i == need - 1 && !passed
                          ? Border.all(color: Colors.white, width: 1.2)
                          : null,
                    ),
                  ),
                ),
                if (i < total - 1) SizedBox(width: 4.w),
              ],
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: <Widget>[
              Text(
                'MIN. GOAL: $need / $total',
                style: PlText.label(color: Colors.white, size: 8.5),
              ),
              const Spacer(),
              Text(
                passed ? 'UNLOCKED' : 'LOCKED',
                style: PlText.label(color: Colors.white, size: 8.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _countCard(String label, int value, int total, bool good) {
    final PlTone tone = good ? PlTone.correct : PlTone.incorrect;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: tone.decoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(label, style: PlText.label(color: tone.text, size: 9)),
              const Spacer(),
              PlStatusIcon(correct: good, size: 16),
            ],
          ),
          SizedBox(height: 4.h),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$value',
                  style: PlText.title(color: tone.text, size: 22),
                ),
                TextSpan(
                  text: ' / $total',
                  style: PlText.body(
                    color: tone.text,
                    size: 12,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(PlChallengeResult r) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: r.correct
            ? Colors.transparent
            : PlColors.redSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: r.correct ? PlColors.lime : PlColors.red,
            ),
            child: Icon(
              r.correct ? Icons.check_rounded : Icons.close_rounded,
              size: 13.sp,
              color: r.correct ? PlColors.darkGreen : Colors.white,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              r.challenge.name,
              style: PlText.body(
                size: 12,
                weight: r.correct ? FontWeight.w500 : FontWeight.w800,
              ),
            ),
          ),
          if (r.correct)
            Row(
              children: <Widget>[
                Icon(
                  Icons.bolt_rounded,
                  size: 13.sp,
                  color: PlColors.darkGreen,
                ),
                Text(
                  '+${r.challenge.xp} XP',
                  style: PlText.label(color: PlColors.darkGreen, size: 9),
                ),
              ],
            )
          else
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: PlColors.redBorder),
              ),
              child: Icon(
                Icons.refresh_rounded,
                size: 14.sp,
                color: PlColors.red,
              ),
            ),
        ],
      ),
    );
  }
}
