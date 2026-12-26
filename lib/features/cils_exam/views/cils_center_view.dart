import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/cils_exam_controller.dart';
import '../data/cils_dummy_data.dart';
import 'widgets/cils_common.dart';

/// "CILS A2 Exam Experience Center": exam modules for Free, Free-used and
/// Pro/Monthly users, plus the Full Simulation / Focused Practice switch.
class CilsCenterView extends StatelessWidget {
  const CilsCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return Obx(() {
      final bool locked = c.locked;
      final bool pro = c.isPro;
      return CefrScaffold(
        top: CefrTopBar(title: 'CILS A2 Assessment', onHelp: showCilsTips),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CefrHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'CILS A2 Assessment',
                              style: PlText.title(
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Run a full timed simulation or jump into any skill module.',
                              style: PlText.body(size: 11, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      const CilsHeroIcon(Icons.emoji_events_rounded),
                    ],
                  ),
                  if (!locked) ...<Widget>[
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        children: <Widget>[
                          _ModeTab(
                            label: 'Full Simulation',
                            icon: Icons.timer_rounded,
                            selected: c.fullSimulation.value,
                            onTap: () => c.fullSimulation.value = true,
                          ),
                          _ModeTab(
                            label: 'Focused Practice',
                            icon: Icons.track_changes_rounded,
                            selected: !c.fullSimulation.value,
                            onTap: () => c.fullSimulation.value = false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 12.h),
            if (locked)
              _FreeUsedCard(onUpgrade: c.openPackages)
            else if (pro)
              const _PlanBar(
                label: 'Monthly Plan',
                value: 14 / 20,
                right: '14/20 left',
              )
            else
              _FreeBar(
                left: c.freeLeft,
                limit: c.freeLimit,
                onUpgrade: c.openPackages,
              ),
            SizedBox(height: 14.h),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Exam modules',
                    style: PlText.body(size: 13, weight: FontWeight.w800),
                  ),
                ),
                if (locked) ...<Widget>[
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 12.sp,
                    color: PlColors.mutedText,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    'LOCKED',
                    style: PlText.label(color: PlColors.mutedText, size: 8.5),
                  ),
                ],
              ],
            ),
            SizedBox(height: 8.h),
            Container(
              decoration: plChunky(
                fill: locked ? const Color(0xFFF3F4F1) : Colors.white,
                radius: 18,
              ),
              child: Column(
                children: <Widget>[
                  for (
                    int i = 0;
                    i < CilsDummyData.sections.length;
                    i++
                  ) ...<Widget>[
                    if (i > 0) const Divider(height: 1, color: PlColors.track),
                    _ModuleRow(
                      section: CilsDummyData.sections[i],
                      locked: locked,
                      onTap: locked
                          ? showCilsUpgradePopup
                          : () => showCilsBriefing(from: i),
                    ),
                  ],
                ],
              ),
            ),
            if (!locked && c.fullSimulation.value) ...<Widget>[
              SizedBox(height: 14.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Timing profile',
                      style: PlText.body(size: 12, weight: FontWeight.w800),
                    ),
                  ),
                  Text('Same tasks & order', style: PlText.caption(size: 10)),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _TimingTile(
                      title: 'Full',
                      subtitle: 'Reference',
                      icon: Icons.timer_rounded,
                      selected: !c.compactTiming.value,
                      onTap: () => c.compactTiming.value = false,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _TimingTile(
                      title: 'Compact',
                      subtitle: '~75 min',
                      icon: Icons.bolt_rounded,
                      selected: c.compactTiming.value,
                      onTap: () => c.compactTiming.value = true,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        bottom: locked
            ? PlButton(
                label: 'Upgrade to Pro Pass',
                leadingIcon: Icons.workspace_premium_rounded,
                onTap: c.openPackages,
              )
            : PlButton(
                label: pro
                    ? 'Start Exam'
                    : c.fullSimulation.value
                    ? 'Set up simulation'
                    : 'Choose practice',
                onTap: showCilsBriefing,
              ),
      );
    });
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 32.h,
          decoration: BoxDecoration(
            color: selected ? CefrColors.yellow : Colors.transparent,
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 12.sp,
                  color: selected ? PlColors.brown : Colors.white70,
                ),
                SizedBox(width: 4.w),
                Text(
                  label,
                  style: PlText.body(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: selected ? PlColors.brown : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FreeBar extends StatelessWidget {
  const _FreeBar({
    required this.left,
    required this.limit,
    required this.onUpgrade,
  });

  final int left;
  final int limit;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: plChunky(
        fill: CefrColors.paleCard,
        border: PlColors.paleGreenBorder,
        shadow: PlColors.paleGreenBorder,
        radius: 14,
        depth: 2,
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.bolt_rounded, size: 14.sp, color: PlColors.darkGreen),
          SizedBox(width: 4.w),
          Text('Free', style: PlText.body(size: 11.5, weight: FontWeight.w800)),
          SizedBox(width: 6.w),
          CefrToneChip('$left/$limit LEFT', size: 8, bordered: true),
          const Spacer(),
          for (int i = 0; i < limit; i++)
            Container(
              width: 10.w,
              height: 5.h,
              margin: EdgeInsets.only(right: 3.w),
              decoration: BoxDecoration(
                color: i < left ? PlColors.darkGreen : PlColors.track,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          SizedBox(width: 6.w),
          CilsUpgradePill(onTap: onUpgrade),
        ],
      ),
    );
  }
}

class _PlanBar extends StatelessWidget {
  const _PlanBar({
    required this.label,
    required this.value,
    required this.right,
  });

  final String label;
  final double value;
  final String right;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
      decoration: plChunky(radius: 14, depth: 2),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.check_circle_rounded,
            size: 14.sp,
            color: PlColors.darkGreen,
          ),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: PlText.body(size: 11.5, weight: FontWeight.w700),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 70.w,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 5.h,
                backgroundColor: PlColors.track,
                color: CefrColors.greenBar,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(right, style: PlText.caption(size: 10)),
        ],
      ),
    );
  }
}

class _FreeUsedCard extends StatelessWidget {
  const _FreeUsedCard({required this.onUpgrade});

  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        fill: const Color(0xFFFFFBEA),
        border: CefrColors.yellow,
        shadow: CefrColors.yellowShadow,
        radius: 18,
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  color: CefrColors.yellow,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(
                  Icons.lock_rounded,
                  size: 16.sp,
                  color: PlColors.brown,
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
                            'Free attempt used',
                            overflow: TextOverflow.ellipsis,
                            style: PlText.body(
                              size: 12,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        const CefrToneChip(
                          '0/1 LEFT',
                          tone: CefrTone.yellow,
                          size: 7.5,
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Upgrade to Pro Pass to unlock unlimited practice and full exam simulations.',
                      style: PlText.caption(size: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: 0,
                    minHeight: 6.h,
                    backgroundColor: PlColors.track,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Text('0% left', style: PlText.caption(size: 9.5)),
              SizedBox(width: 8.w),
              CilsUpgradePill(onTap: onUpgrade, dark: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.section,
    required this.locked,
    required this.onTap,
  });

  final CilsSection section;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
        child: Row(
          children: <Widget>[
            CilsSectionIcon(section, size: 30, muted: locked, solid: !locked),
            SizedBox(width: 9.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        section.name,
                        style: PlText.body(
                          size: 12.5,
                          weight: FontWeight.w800,
                          color: locked ? PlColors.mutedText : PlColors.text,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      CefrToneChip(
                        section.english,
                        tone: locked ? CefrTone.green : section.tone,
                        size: 7,
                      ),
                    ],
                  ),
                  Text('2 tasks', style: PlText.caption(size: 10)),
                ],
              ),
            ),
            if (locked)
              PlPill(
                section.timeLabel.replaceAll('mins', 'mins'),
                icon: Icons.lock_outline_rounded,
                color: PlColors.mutedText,
              )
            else
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
                decoration: plChunky(
                  fill: section.solid,
                  border: section.solid,
                  shadow: Colors.black26,
                  radius: 20,
                  depth: 2,
                ),
                child: Text(
                  section.timeLabel,
                  style: PlText.label(color: Colors.white, size: 9),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimingTile extends StatelessWidget {
  const _TimingTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CefrSelectTile(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: PlText.body(size: 12, weight: FontWeight.w800),
                ),
                Text(subtitle, style: PlText.caption(size: 9.5)),
              ],
            ),
          ),
          Icon(
            icon,
            size: 16.sp,
            color: selected ? PlColors.darkGreen : PlColors.faintText,
          ),
        ],
      ),
    );
  }
}
