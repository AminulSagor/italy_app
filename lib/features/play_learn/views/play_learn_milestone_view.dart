import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/play_learn_controller.dart';
import '../data/play_learn_dummy_data.dart';
import '../models/play_learn_models.dart';
import '../play_learn_style.dart';
import 'widgets/pl_common.dart';
import 'widgets/pl_trail.dart';

/// "Milestone Detail": the four-skill trail for the active milestone.
class PlayLearnMilestoneView extends GetView<PlayLearnController> {
  const PlayLearnMilestoneView({super.key});

  /// Fractional node centres inside the trail card (Reading → Writing).
  static const Map<PlSkill, Offset> _positions = <PlSkill, Offset>{
    PlSkill.reading: Offset(0.2, 0.1),
    PlSkill.listening: Offset(0.8, 0.3),
    PlSkill.speaking: Offset(0.3, 0.56),
    PlSkill.writing: Offset(0.78, 0.78),
  };

  static const Map<PlSkill, String> _ctaText = <PlSkill, String>{
    PlSkill.reading: 'Read the platform notice',
    PlSkill.listening: 'Listen to the station announcement',
    PlSkill.speaking: 'Ask the ticket agent aloud',
    PlSkill.writing: 'Write a message about your trip',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlColors.background,
      body: Obx(() {
        final PlTrailOutcome? outcome = controller.lastOutcome.value;
        return Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _topRow(),
                          SizedBox(height: 12.h),
                          _milestoneBar(),
                          SizedBox(height: 12.h),
                          Text(
                            'Milestone Skill Trail',
                            style: PlText.body(
                              size: 13,
                              weight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Expanded(child: _trailCard()),
                          SizedBox(height: 12.h),
                          _nextCta(),
                        ],
                      ),
                    ),
                  ),
                ),
                PlBottomTabs(
                  items: const <(IconData, String)>[
                    (Icons.map_outlined, 'Map'),
                    (Icons.dashboard_rounded, 'Milestone'),
                    (Icons.emoji_events_outlined, 'Badges'),
                  ],
                  selected: 1,
                  onTap: (int i) {
                    if (i == 0) Get.back<void>();
                    if (i == 2) _comingSoon('Badges');
                  },
                ),
              ],
            ),
            if (outcome != null) ...<Widget>[
              Positioned.fill(
                child: GestureDetector(
                  onTap: controller.dismissOutcome,
                  child: Container(color: const Color(0x99E6E8E3)),
                ),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 28.w),
                  child: _outcomeToast(outcome),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _topRow() {
    return Row(
      children: <Widget>[
        PlPressable(
          onTap: Get.back,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: plChunky(
              radius: 20,
              depth: 2.5,
              border: PlColors.darkGreen,
              shadow: PlColors.darkGreen,
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.arrow_back_rounded,
                  size: 14.sp,
                  color: PlColors.darkGreen,
                ),
                SizedBox(width: 4.w),
                Text(
                  'Milestone Map',
                  style: PlText.body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: PlColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        _StatsPills(controller: controller),
      ],
    );
  }

  Widget _milestoneBar() {
    final int done = controller.completedCount;
    return PlCard(
      fill: PlColors.darkGreen,
      border: PlColors.darkGreenShadow,
      shadow: PlColors.darkGreenShadow,
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26.w,
                height: 26.w,
                decoration: BoxDecoration(
                  color: PlColors.darkGreenShadow,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.confirmation_number_rounded,
                  size: 15.sp,
                  color: PlColors.lime,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  PlayLearnDummyData.activeMilestoneShortTitle,
                  style: PlText.body(
                    size: 13,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              PlPill('$done/4', fill: PlColors.lime, border: PlColors.lime),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: done / 4,
              minHeight: 6.h,
              color: PlColors.lime,
              backgroundColor: PlColors.darkGreenShadow,
            ),
          ),
        ],
      ),
    );
  }

  Widget _trailCard() {
    final List<PlSkill> order = PlayLearnController.trailOrder;
    final List<PlTrailSegment> segments = <PlTrailSegment>[];
    for (int i = 0; i < order.length - 1; i++) {
      final bool walked =
          controller.trail[order[i + 1]] != PlTrailStatus.locked &&
          controller.trail[order[i]] == PlTrailStatus.done;
      segments.add(
        PlTrailSegment(
          from: _positions[order[i]]!,
          to: _positions[order[i + 1]]!,
          color: walked ? PlColors.darkGreen : PlColors.border,
          dashed: !walked,
        ),
      );
    }
    final bool allDone = controller.completedCount == order.length;
    segments.add(
      PlTrailSegment(
        from: _positions[PlSkill.writing]!,
        to: const Offset(0.5, 0.95),
        color: allDone ? PlColors.darkGreen : PlColors.border,
        dashed: !allDone,
      ),
    );

    return Container(
      decoration: plChunky(radius: 24, depth: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.r),
        child: PlGridBackground(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(painter: PlTrailPainter(segments)),
                  ),
                  for (final PlSkill skill in order) _node(skill, box),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10.h,
                    child: Center(child: _finishPill(allDone)),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _node(PlSkill skill, BoxConstraints box) {
    final PlTrailStatus status = controller.trail[skill]!;
    final Offset p = _positions[skill]!;
    final double w = 100.w;
    final bool next = status == PlTrailStatus.next;
    final double nodeSize = next ? 58 : 48;
    // Centre the circle (not the whole column) on the trail point.
    final double captionH = next ? 22.h : 0;
    return Positioned(
      left: p.dx * box.maxWidth - w / 2,
      top: p.dy * box.maxHeight - (nodeSize.w + 10.w) / 2 - captionH,
      width: w,
      child: PlTrailNode(
        icon: skill.icon,
        label: skill.label,
        size: nodeSize,
        caption: next ? 'NEXT UP' : null,
        look: switch (status) {
          PlTrailStatus.done => PlNodeLook.done,
          PlTrailStatus.next => PlNodeLook.current,
          PlTrailStatus.locked => PlNodeLook.locked,
        },
        onTap: status == PlTrailStatus.locked
            ? () =>
                  _comingSoon('${skill.label} unlocks after the previous trail')
            : () => controller.startSkill(skill),
      ),
    );
  }

  Widget _finishPill(bool allDone) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: plChunky(
        fill: PlColors.peach,
        border: PlColors.peachBorder,
        shadow: PlColors.peachBorder,
        radius: 20,
        depth: 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            allDone ? Icons.emoji_events_rounded : Icons.emoji_events_outlined,
            size: 13.sp,
            color: PlColors.brown,
          ),
          SizedBox(width: 4.w),
          Text(
            'FINISH TRAIL',
            style: PlText.label(size: 9, color: PlColors.brown),
          ),
          SizedBox(width: 6.w),
          const PlPill(
            '+150 XP',
            icon: Icons.bolt_rounded,
            fill: PlColors.lime,
            border: PlColors.limeShadow,
          ),
        ],
      ),
    );
  }

  Widget _nextCta() {
    final PlSkill? next = controller.nextSkill;
    if (next == null) {
      return PlCard(
        fill: PlColors.paleGreen,
        border: PlColors.paleGreenBorder,
        shadow: PlColors.paleGreenBorder,
        child: Row(
          children: <Widget>[
            Icon(
              Icons.celebration_rounded,
              size: 22.sp,
              color: PlColors.darkGreen,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'Milestone complete! +150 XP added to your journey.',
                style: PlText.body(size: 13, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
      );
    }
    return PlCard(
      fill: PlColors.peach,
      border: PlColors.peachBorder,
      shadow: PlColors.peachBorder,
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 10.w, 10.h),
      child: Row(
        children: <Widget>[
          Container(
            width: 34.w,
            height: 34.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: PlColors.brown,
            ),
            child: Icon(next.icon, size: 17.sp, color: PlColors.peach),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              _ctaText[next]!,
              style: PlText.body(size: 13, weight: FontWeight.w800),
            ),
          ),
          SizedBox(
            width: 116.w,
            child: PlButton(
              label: '${next.shortLabel} Now',
              style: PlButtonStyle.lime,
              icon: Icons.play_arrow_rounded,
              height: 40,
              onTap: () => controller.startSkill(next),
            ),
          ),
        ],
      ),
    );
  }

  Widget _outcomeToast(PlTrailOutcome o) {
    return PlToastCard(
      icon: o.passed ? Icons.check_rounded : Icons.close_rounded,
      iconColor: o.passed ? PlColors.darkGreen : PlColors.red,
      iconFill: o.passed ? PlColors.lime : PlColors.redSoft,
      title: '${o.skill.label} Trail ${o.passed ? 'Complete' : 'Incomplete'}',
      subtitle: o.passed
          ? '${o.correct}/${o.total} passed · +${o.xp} XP'
          : '${o.correct}/${o.total} passed · Requirement not met',
      onClose: controller.dismissOutcome,
      action: PlButton(
        label: 'Retry',
        uppercase: true,
        style: o.passed ? PlButtonStyle.lime : PlButtonStyle.danger,
        leadingIcon: Icons.refresh_rounded,
        height: 42,
        onTap: () {
          controller.dismissOutcome();
          controller.startSkill(o.skill);
        },
      ),
    );
  }

  void _comingSoon(String message) {
    Get.closeCurrentSnackbar();
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 2),
        backgroundColor: PlColors.darkGreen,
        borderRadius: 16,
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

class _StatsPills extends StatelessWidget {
  const _StatsPills({required this.controller});

  final PlayLearnController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: <Widget>[
          PlPill(
            '${controller.streak.value}',
            icon: Icons.local_fire_department_rounded,
            fill: PlColors.peach,
            border: PlColors.peachBorder,
            color: PlColors.brown,
          ),
          SizedBox(width: 6.w),
          PlPill(
            '${controller.xp.value} XP',
            icon: Icons.bolt_rounded,
            fill: PlColors.limeSoft,
            border: PlColors.limeShadow,
            color: PlColors.deepText,
          ),
        ],
      ),
    );
  }
}

/// Exposed so the map screen can reuse the same streak / XP pills.
class PlStatsPills extends StatelessWidget {
  const PlStatsPills({super.key});

  @override
  Widget build(BuildContext context) =>
      _StatsPills(controller: Get.find<PlayLearnController>());
}
