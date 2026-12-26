import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/cils_exam_controller.dart';
import '../data/cils_dummy_data.dart';
import 'widgets/cils_common.dart';

/// "CILS Preparation — A2" home: free attempts, limit reached and Pro states.
class CilsPrepView extends StatelessWidget {
  const CilsPrepView({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return CefrScaffold(
      top: CefrTopBar(title: 'Exam Experience Centre', onHelp: showCilsTips),
      body: Obx(() {
        final bool locked = c.locked;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CefrHeroCard(
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'CILS Preparation — A2',
                          style: PlText.title(color: Colors.white, size: 18),
                        ),
                      ),
                      const CilsHeroIcon(Icons.school_rounded),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  PlPressable(
                    onTap: locked ? showCilsUpgradePopup : c.openCenter,
                    child: Container(
                      height: 42.h,
                      alignment: Alignment.center,
                      decoration: plChunky(
                        fill: CefrColors.yellow,
                        border: CefrColors.yellowShadow,
                        shadow: CefrColors.yellowShadow,
                        radius: 14,
                        depth: 3,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'Open Exam Center',
                            style: PlText.body(
                              size: 13,
                              weight: FontWeight.w800,
                              color: PlColors.deepText,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16.sp,
                            color: PlColors.deepText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            if (c.isPro) ...<Widget>[
              PlSectionLabel(
                'PREVIOUS ATTEMPTS',
                trailing: CefrToneChip(
                  '+24 pts',
                  icon: Icons.trending_up_rounded,
                  size: 8.5,
                  bordered: true,
                ),
              ),
              SizedBox(height: 8.h),
              const _PreviousAttempts(),
              SizedBox(height: 10.h),
              PlButton(
                label: 'View All Attempts',
                style: PlButtonStyle.outline,
                height: 40,
                onTap: c.openHistory,
              ),
            ] else
              _FreeAttemptsCard(c: c),
            SizedBox(height: 18.h),
            Row(
              children: <Widget>[
                Icon(
                  Icons.track_changes_rounded,
                  size: 14.sp,
                  color: PlColors.darkGreen,
                ),
                SizedBox(width: 5.w),
                Expanded(
                  child: Text(
                    'CILS A2 SKILL MAP',
                    style: PlText.label(color: PlColors.text, size: 9.5),
                  ),
                ),
                if (locked)
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.lock_rounded,
                        size: 11.sp,
                        color: PlColors.red,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'ALL MODULES LOCKED',
                        style: PlText.label(color: PlColors.red, size: 8.5),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            _SkillMap(locked: locked, onUnlock: showCilsUpgradePopup),
            const CilsFooterNote(),
          ],
        );
      }),
    );
  }
}

class _FreeAttemptsCard extends StatelessWidget {
  const _FreeAttemptsCard({required this.c});

  final CilsExamController c;

  @override
  Widget build(BuildContext context) {
    final bool locked = c.locked;
    final Color accent = locked ? PlColors.red : PlColors.darkGreen;
    return GestureDetector(
      onTap: c.toggleTierDemo,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: plChunky(
          fill: locked ? const Color(0xFFFFF7F5) : Colors.white,
          border: locked ? PlColors.redBorder : PlColors.border,
          shadow: locked ? PlColors.redBorder : PlColors.borderShadow,
          radius: 18,
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: locked ? PlColors.redSoft : PlColors.paleGreen,
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                  child: Icon(
                    locked
                        ? Icons.hourglass_disabled_rounded
                        : Icons.hourglass_top_rounded,
                    size: 16.sp,
                    color: accent,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              'Free Attempts',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PlText.body(
                                size: 12,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          CefrToneChip(
                            '${c.freeLeft}/${c.freeLimit} LEFT',
                            tone: locked ? CefrTone.red : CefrTone.green,
                            size: 8,
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        locked
                            ? 'Limit reached · Upgrade to unlock'
                            : '${c.freeUsed.value} used · Upgrade for unlimited',
                        style: PlText.caption(size: 10.5),
                      ),
                    ],
                  ),
                ),
                CilsUpgradePill(onTap: c.openPackages),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: <Widget>[
                for (int i = 0; i < c.freeLimit; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: 6.w),
                  Expanded(
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: locked
                            ? PlColors.red
                            : i < c.freeUsed.value
                            ? PlColors.darkGreen
                            : PlColors.track,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviousAttempts extends StatelessWidget {
  const _PreviousAttempts();

  @override
  Widget build(BuildContext context) {
    final List<CilsAttempt> list = CilsDummyData.attempts.sublist(0, 3);
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: plChunky(radius: 18),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < list.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == list.length - 1 ? 0 : 8.h),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 16.w,
                    height: 16.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: list[i].tone.text,
                    ),
                    child: i == 0
                        ? Icon(
                            Icons.check_rounded,
                            size: 11.sp,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: list[i].tone.fill,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: list[i].tone.border),
                      ),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                list[i].date,
                                style: PlText.body(
                                  size: 11,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: CefrToneChip(
                                    i == 2 ? 'BASELINE' : list[i].label,
                                    tone: list[i].tone,
                                    size: 7.5,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text.rich(
                                TextSpan(
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: '${list[i].score}',
                                      style: PlText.body(
                                        size: 12,
                                        weight: FontWeight.w800,
                                        color: list[i].tone.text,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '/100',
                                      style: PlText.caption(size: 9),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: LinearProgressIndicator(
                              value: list[i].score / 100,
                              minHeight: 4.h,
                              backgroundColor: Colors.white,
                              color: list[i].tone.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Zig-zag skill cards connected by dashed curves, ending in the Exam Summit.
class _SkillMap extends StatelessWidget {
  const _SkillMap({required this.locked, required this.onUnlock});

  final bool locked;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    const List<CilsSection> s = CilsDummyData.sections;
    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 12.h, 10.w, 12.h),
      decoration: plChunky(
        fill: locked ? const Color(0xFFF3F4F1) : const Color(0xFFF9FBF6),
        radius: 20,
        depth: 2,
      ),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < s.length; i++) ...<Widget>[
            _Connector(
              show: i > 0,
              toRight: i.isOdd,
              color: locked
                  ? PlColors.border
                  : s[i - (i > 0 ? 1 : 0)].tone.border,
            ),
            Align(
              alignment: i.isEven
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.72,
                child: _SkillCard(
                  index: i,
                  section: s[i],
                  locked: locked,
                  onTap: locked ? onUnlock : () => c.startExam(from: i),
                ),
              ),
            ),
          ],
          _Connector(
            show: true,
            toRight: false,
            color: locked ? PlColors.border : s.last.tone.border,
          ),
          PlPressable(
            onTap: locked ? onUnlock : c.openCenter,
            depth: 2,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              decoration: plChunky(
                fill: locked ? Colors.white : CefrColors.yellowSoft,
                border: locked ? PlColors.border : CefrColors.yellow,
                shadow: locked
                    ? PlColors.borderShadow
                    : CefrColors.yellowShadow,
                radius: 30,
                depth: 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 22.w,
                    height: 22.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: locked ? PlColors.chip : CefrColors.yellow,
                    ),
                    child: Icon(
                      locked ? Icons.lock_rounded : Icons.flag_rounded,
                      size: 12.sp,
                      color: locked ? PlColors.mutedText : PlColors.brown,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    locked
                        ? 'UNLOCK FULL CILS A2 MOCK'
                        : 'EXAM SUMMIT · CILS A2 MOCK',
                    style: PlText.label(
                      color: locked ? PlColors.mutedText : PlColors.brown,
                      size: 9,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    locked
                        ? Icons.lock_outline_rounded
                        : Icons.arrow_forward_rounded,
                    size: 13.sp,
                    color: locked ? PlColors.faintText : PlColors.brown,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.index,
    required this.section,
    required this.locked,
    required this.onTap,
  });

  final int index;
  final CilsSection section;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final CefrTone tone = section.tone;
    return PlPressable(
      onTap: onTap,
      depth: 2,
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: plChunky(
          fill: locked ? Colors.white : tone.fill,
          border: locked ? PlColors.border : tone.border,
          shadow: locked ? PlColors.borderShadow : tone.border,
          radius: 14,
          depth: 3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 16.w,
                          height: 16.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: locked ? PlColors.mutedText : section.solid,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: PlText.label(color: Colors.white, size: 8),
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Icon(
                          section.icon,
                          size: 13.sp,
                          color: locked ? PlColors.mutedText : tone.text,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          section.name,
                          style: PlText.body(
                            size: 11.5,
                            weight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          section.english,
                          style: PlText.label(
                            color: locked ? PlColors.faintText : tone.text,
                            size: 7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (locked) ...<Widget>[
                  SizedBox(width: 4.w),
                  const PlPill('LOCKED', icon: Icons.lock_rounded),
                ],
              ],
            ),
            SizedBox(height: 7.h),
            Row(
              children: <Widget>[
                for (int p = 0; p < section.parts.length; p++) ...<Widget>[
                  if (p > 0) SizedBox(width: 5.w),
                  Expanded(
                    child: _PartChip(
                      text: section.parts[p],
                      done: !locked && p == 0,
                      locked: locked,
                      tone: tone,
                      solid: section.solid,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PartChip extends StatelessWidget {
  const _PartChip({
    required this.text,
    required this.done,
    required this.locked,
    required this.tone,
    required this.solid,
  });

  final String text;
  final bool done;
  final bool locked;
  final CefrTone tone;
  final Color solid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: done ? solid : Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: locked ? PlColors.border : tone.border),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PlText.body(
                size: 9.5,
                weight: FontWeight.w700,
                color: done ? Colors.white : PlColors.text,
              ),
            ),
          ),
          Icon(
            locked
                ? Icons.lock_outline_rounded
                : done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 11.sp,
            color: locked
                ? PlColors.faintText
                : done
                ? Colors.white
                : tone.border,
          ),
        ],
      ),
    );
  }
}

/// Dashed curve between two zig-zag cards.
class _Connector extends StatelessWidget {
  const _Connector({
    required this.show,
    required this.toRight,
    required this.color,
  });

  final bool show;
  final bool toRight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (!show) return const SizedBox.shrink();
    return SizedBox(
      height: 18.h,
      width: double.infinity,
      child: CustomPaint(painter: _DashCurvePainter(toRight, color)),
    );
  }
}

class _DashCurvePainter extends CustomPainter {
  _DashCurvePainter(this.toRight, this.color);

  final bool toRight;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final double a = size.width * (toRight ? 0.36 : 0.64);
    final double b = size.width * (toRight ? 0.64 : 0.36);
    final Path path = Path()
      ..moveTo(a, 0)
      ..cubicTo(a, size.height * 0.8, b, size.height * 0.2, b, size.height);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashCurvePainter old) =>
      old.toRight != toRight || old.color != color;
}
