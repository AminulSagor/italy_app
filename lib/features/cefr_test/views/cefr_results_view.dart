import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../data/cefr_dummy_data.dart';
import '../models/cefr_models.dart';
import 'widgets/cefr_common.dart';

/// "Your Italian Placement" – level result + skill breakdown.
class CefrResultsView extends StatelessWidget {
  const CefrResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    final CefrTestController c = cefrFind(CefrTestController.new);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) c.exitTest();
      },
      child: CefrScaffold(
        top: CefrTopBar(
          title: 'Your Italian Placement',
          onLeading: c.exitTest,
          onHelp: () => showCefrScoringDialog(context),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CefrHeroCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'CONGRATULAZIONI',
                          style: PlText.label(
                            color: PlColors.limeSoft,
                            size: 9,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text: CefrDummyData.resultLevel,
                                style: PlText.title(
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              TextSpan(
                                text: ' ${CefrDummyData.resultName}',
                                style: PlText.title(
                                  color: Colors.white,
                                  size: 17,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          CefrDummyData.resultTagline,
                          style: PlText.caption(
                            color: PlColors.limeSoft,
                            size: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const CefrYellowBadge(icon: Icons.eco_rounded),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: <Widget>[
                Text(
                  'Skill breakdown',
                  style: PlText.body(size: 13, weight: FontWeight.w800),
                ),
                const Spacer(),
                Text('CEFR scale', style: PlText.caption(size: 10)),
              ],
            ),
            SizedBox(height: 10.h),
            for (final CefrSkillResult s in CefrDummyData.skills)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _SkillCard(skill: s),
              ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: plChunky(
                fill: CefrColors.paleCard,
                border: PlColors.paleGreenBorder,
                shadow: PlColors.paleGreenBorder,
                radius: 14,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 15.sp,
                    color: PlColors.darkGreen,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: PlText.body(size: 11.5),
                        children: <InlineSpan>[
                          TextSpan(
                            text: 'Next focus: ',
                            style: PlText.body(
                              size: 11.5,
                              weight: FontWeight.w800,
                              color: PlColors.darkGreen,
                            ),
                          ),
                          const TextSpan(text: CefrDummyData.nextFocus),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PlButton(
              label: 'Start ${CefrDummyData.resultLevel} pathway',
              onTap: () {
                c.exitTest();
                Get.snackbar(
                  'A2 pathway',
                  'Your learning path is set to A2 Elementary (demo).',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            SizedBox(height: 8.h),
            PlButton(
              label: 'View detailed report',
              style: PlButtonStyle.outline,
              icon: null,
              height: 44,
              onTap: c.openDetailedResults,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.skill});

  final CefrSkillResult skill;

  @override
  Widget build(BuildContext context) {
    final Color bar = skill.tone == CefrTone.blue
        ? CefrColors.blueBar
        : CefrColors.greenBar;
    return PlCard(
      padding: EdgeInsets.all(12.w),
      radius: 16,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              CefrIconBox(skill.icon, tone: skill.tone, size: 30),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      skill.name,
                      style: PlText.body(size: 12.5, weight: FontWeight.w800),
                    ),
                    Text(skill.subtitle, style: PlText.caption(size: 10)),
                  ],
                ),
              ),
              CefrToneChip(
                skill.level,
                tone: skill.tone == CefrTone.blue
                    ? CefrTone.blue
                    : CefrTone.green,
                size: 9,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: <Widget>[
              Expanded(
                child: _Bar(value: skill.percent, color: bar),
              ),
              SizedBox(width: 10.w),
              Text(
                '${(skill.percent * 100).round()}%',
                style: PlText.label(size: 9.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6.r),
      child: SizedBox(
        height: 7.h,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: ColoredBox(color: PlColors.track)),
            FractionallySizedBox(
              widthFactor: value,
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class CefrProgressBar extends _Bar {
  const CefrProgressBar({
    super.key,
    required super.value,
    required super.color,
  });
}

/// "How Your Score Works" popup (CILS & CEFR scoring methodology).
void showCefrScoringDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (BuildContext context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        decoration: plChunky(radius: 22, depth: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const CefrIconBox(
                  Icons.insert_chart_rounded,
                  tone: CefrTone.red,
                  size: 36,
                ),
                const Spacer(),
                PlCircleButton(
                  icon: Icons.close_rounded,
                  size: 28,
                  onTap: Get.back,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              'CILS & CEFR SCORING',
              style: PlText.label(size: 9, color: PlColors.red),
            ),
            SizedBox(height: 4.h),
            Text('How Your Score Works', style: PlText.title(size: 18)),
            SizedBox(height: 6.h),
            Text(
              'Your placement blends adaptive speaking, vocabulary, and grammar '
              'checks against official CEFR A0–B2 bands.',
              style: PlText.body(size: 12, color: PlColors.mutedText),
            ),
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: CefrColors.paleCard,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: PlColors.paleGreenBorder),
              ),
              child: Column(
                children: <Widget>[
                  for (final CefrScoreWeight w in CefrDummyData.weights)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            w.icon,
                            size: 14.sp,
                            color: w.tone == CefrTone.red
                                ? PlColors.red
                                : PlColors.darkGreen,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              w.label,
                              style: PlText.body(
                                size: 11.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          CefrToneChip(
                            w.percent,
                            tone: w.tone,
                            size: 9,
                            bordered: true,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            PlButton(label: 'Got it', icon: null, onTap: Get.back),
          ],
        ),
      ),
    ),
  );
}
