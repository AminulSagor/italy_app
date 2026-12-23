import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/play_learn_controller.dart';
import '../data/play_learn_dummy_data.dart';
import '../models/play_learn_models.dart';
import '../play_learn_style.dart';
import 'play_learn_milestone_view.dart' show PlStatsPills;
import 'widgets/pl_common.dart';
import 'widgets/pl_trail.dart';

/// "Italy Milestone Map": the Play & Learn home with every region and
/// milestone of the journey.
class PlayLearnMapView extends StatefulWidget {
  const PlayLearnMapView({super.key});

  @override
  State<PlayLearnMapView> createState() => _PlayLearnMapViewState();
}

class _PlayLearnMapViewState extends State<PlayLearnMapView> {
  final PlayLearnController controller = Get.isRegistered<PlayLearnController>()
      ? Get.find<PlayLearnController>()
      : Get.put<PlayLearnController>(PlayLearnController());
  PlMilestone? _lockedToast;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlColors.background,
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: PlGridBackground(
                    child: CustomScrollView(
                      slivers: <Widget>[
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                          sliver: SliverToBoxAdapter(child: _header()),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                          sliver: SliverToBoxAdapter(child: Obx(_activeCard)),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                          sliver: SliverList.list(
                            children: <Widget>[
                              for (final PlRegion region
                                  in PlayLearnDummyData.regions)
                                _region(region),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 13.sp,
                                    color: PlColors.mutedText,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'New Italian regions & milestones added regularly',
                                    style: PlText.caption(size: 10.5),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PlBottomTabs(
                items: const <(IconData, String)>[
                  (Icons.explore_rounded, 'Journey'),
                  (Icons.history_rounded, 'Review'),
                  (Icons.emoji_events_outlined, 'Badges'),
                ],
                selected: 0,
                onTap: (int i) {
                  if (i == 0) return;
                  Get.closeCurrentSnackbar();
                  Get.showSnackbar(
                    GetSnackBar(
                      message: i == 1
                          ? 'Review is coming soon'
                          : 'Badges are coming soon',
                      duration: const Duration(seconds: 2),
                      backgroundColor: PlColors.darkGreen,
                      borderRadius: 16,
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                },
              ),
            ],
          ),
          if (_lockedToast != null) ...<Widget>[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _lockedToast = null),
                child: Container(color: const Color(0x99E6E8E3)),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 34.w),
                child: PlToastCard(
                  icon: Icons.warning_amber_rounded,
                  iconColor: PlColors.brown,
                  iconFill: PlColors.peach,
                  title: 'Milestone ${_lockedToast!.number} Locked',
                  subtitle: '${_xpNeeded(_lockedToast!)} XP needed to unlock',
                  onClose: () => setState(() => _lockedToast = null),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _xpNeeded(PlMilestone m) => (m.number - 4) * 80;

  Widget _header() {
    return Row(
      children: <Widget>[
        GestureDetector(
          onTap: Get.back<void>,
          child: Container(
            padding: EdgeInsets.fromLTRB(6.w, 5.h, 12.w, 5.h),
            decoration: plChunky(
              fill: PlColors.darkGreen,
              border: PlColors.darkGreenShadow,
              shadow: PlColors.darkGreenShadow,
              radius: 22,
              depth: 2.5,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 22.w,
                  height: 22.w,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: PlColors.lime,
                  ),
                  child: Icon(
                    Icons.map_rounded,
                    size: 13.sp,
                    color: PlColors.darkGreen,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  'Italy Journey',
                  style: PlText.body(
                    size: 12,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        const PlStatsPills(),
      ],
    );
  }

  Widget _activeCard() {
    final PlSkill? next = controller.nextSkill;
    final int done = controller.completedCount;
    return PlCard(
      fill: PlColors.darkGreen,
      border: PlColors.darkGreenShadow,
      shadow: PlColors.darkGreenShadow,
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: PlColors.lime,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.confirmation_number_rounded,
                  size: 18.sp,
                  color: PlColors.darkGreen,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      PlayLearnDummyData.activeMilestoneCategory,
                      style: PlText.label(color: PlColors.lime, size: 9),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      PlayLearnDummyData.activeMilestoneTitle,
                      style: PlText.title(color: Colors.white, size: 16),
                    ),
                  ],
                ),
              ),
              PlPill('$done / 4', fill: PlColors.lime, border: PlColors.lime),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: <Widget>[
              Text(
                '$done of 4 challenges complete',
                style: PlText.label(color: PlColors.limeSoft, size: 9),
              ),
              const Spacer(),
              Text(
                '${done * 25}%',
                style: PlText.label(color: PlColors.limeSoft, size: 9),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: done / 4,
              minHeight: 6.h,
              color: PlColors.lime,
              backgroundColor: PlColors.darkGreenShadow,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: <Widget>[
              for (final PlSkill skill
                  in PlayLearnController.trailOrder) ...<Widget>[
                Expanded(child: _skillChip(skill)),
                if (skill != PlSkill.writing) SizedBox(width: 6.w),
              ],
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: controller.openMilestone,
                child: Container(
                  height: 42.h,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: PlColors.darkGreenShadow,
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(color: const Color(0x669DF06A)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.fast_forward_rounded,
                        size: 14.sp,
                        color: PlColors.limeSoft,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Trail',
                        style: PlText.body(
                          size: 11,
                          weight: FontWeight.w800,
                          color: PlColors.limeSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: PlButton(
                  label: next == null
                      ? 'Review milestone'
                      : 'Continue ${next.label}',
                  style: PlButtonStyle.lime,
                  icon: Icons.play_arrow_rounded,
                  height: 42,
                  onTap: () {
                    if (next == null) {
                      controller.openMilestone();
                    } else {
                      controller.startSkill(next);
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skillChip(PlSkill skill) {
    final PlTrailStatus status = controller.trail[skill]!;
    final (Color fill, Color fg, Color border) = switch (status) {
      PlTrailStatus.done => (PlColors.lime, PlColors.deepText, PlColors.lime),
      PlTrailStatus.next => (
        PlColors.peach,
        PlColors.brown,
        PlColors.peachBorder,
      ),
      PlTrailStatus.locked => (
        Colors.transparent,
        PlColors.limeSoft,
        const Color(0x669DF06A),
      ),
    };
    return GestureDetector(
      onTap: status == PlTrailStatus.locked
          ? null
          : () => controller.startSkill(skill),
      child: Container(
        height: 28.h,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(skill.icon, size: 12.sp, color: fg),
            SizedBox(width: 3.w),
            Text(
              skill.shortLabel,
              style: PlText.label(
                color: fg,
                size: 9,
              ).copyWith(letterSpacing: 0),
            ),
          ],
        ),
      ),
    );
  }

  // -- regions --------------------------------------------------------------

  Widget _region(PlRegion region) {
    final (
      Color fill,
      Color border,
      Color iconFill,
      Color iconColor,
    ) = switch (region.state) {
      PlRegionState.done => (
        PlColors.peach,
        PlColors.peachBorder,
        PlColors.brown,
        PlColors.peach,
      ),
      PlRegionState.active => (
        PlColors.limeSoft,
        PlColors.darkGreen,
        PlColors.darkGreen,
        PlColors.lime,
      ),
      PlRegionState.upcoming => (
        Colors.white,
        PlColors.border,
        PlColors.chip,
        PlColors.mutedText,
      ),
    };
    return Column(
      children: <Widget>[
        Container(
          padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
          decoration: plChunky(
            fill: fill,
            border: border,
            shadow: border,
            radius: 18,
            depth: 3,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconFill,
                ),
                child: Icon(region.icon, size: 16.sp, color: iconColor),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      region.category,
                      style: PlText.label(size: 8.5, color: PlColors.mutedText),
                    ),
                    Text(
                      region.title,
                      style: PlText.body(size: 14, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              PlPill(
                region.badge,
                fill: region.state == PlRegionState.active
                    ? PlColors.darkGreen
                    : Colors.white,
                border: region.state == PlRegionState.active
                    ? PlColors.darkGreen
                    : PlColors.border,
                color: region.state == PlRegionState.active
                    ? PlColors.lime
                    : PlColors.text,
              ),
            ],
          ),
        ),
        _regionTrail(region),
        if (region.aheadLabel != null) ...<Widget>[
          PlConnectorPill(
            region.aheadLabel!,
            highlight: region.state == PlRegionState.done,
            icon: region.state == PlRegionState.done
                ? Icons.directions_transit_rounded
                : Icons.signpost_rounded,
          ),
          SizedBox(height: 14.h),
        ],
      ],
    );
  }

  Widget _regionTrail(PlRegion region) {
    final List<PlMilestone> ms = region.milestones;
    final double rowH = 118.h;
    final double height = rowH * ms.length + 12.h;

    // Active region: the current milestone sits in the middle with the two
    // locked ones branching below it.
    final bool branch = region.state == PlRegionState.active && ms.length == 3;
    final List<Offset> pos = <Offset>[];
    if (branch) {
      pos.addAll(const <Offset>[
        Offset(0.5, 0.25),
        Offset(0.22, 0.72),
        Offset(0.78, 0.72),
      ]);
    } else {
      for (int i = 0; i < ms.length; i++) {
        final double x = ms[i].isFinale
            ? 0.5
            : (ms[i].alignRight ? 0.72 : (i == 0 ? 0.3 : 0.24));
        pos.add(Offset(x, (i + 0.5) / ms.length));
      }
    }

    final Color pathColor = switch (region.state) {
      PlRegionState.done => const Color(0xFFF2B27A),
      PlRegionState.active => const Color(0xFFBFC7B5),
      PlRegionState.upcoming => PlColors.border,
    };

    final List<PlTrailSegment> segments = <PlTrailSegment>[
      PlTrailSegment(from: Offset(0.5, 0), to: pos.first, color: pathColor),
      for (int i = 0; i < pos.length - 1; i++)
        PlTrailSegment(
          from: branch ? pos.first : pos[i],
          to: pos[i + 1],
          color: pathColor,
          dashed:
              ms[i + 1].status == PlNodeStatus.skipped ||
              ms[i + 1].status == PlNodeStatus.locked,
        ),
      if (!branch)
        PlTrailSegment(
          from: pos.last,
          to: const Offset(0.5, 1),
          color: pathColor,
          dashed: true,
        ),
    ];

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(painter: PlTrailPainter(segments, width: 4)),
              ),
              for (int i = 0; i < ms.length; i++)
                _milestoneNode(ms[i], pos[i], box),
            ],
          );
        },
      ),
    );
  }

  Widget _milestoneNode(PlMilestone m, Offset p, BoxConstraints box) {
    final bool active = m.status == PlNodeStatus.active;
    final double size = active ? 60 : (m.isFinale ? 62 : 48);
    final double w = 130.w;
    final double captionH = active ? 22.h : 0;
    return Positioned(
      left: p.dx * box.maxWidth - w / 2,
      top: p.dy * box.maxHeight - (size.w + 10.w) / 2 - captionH,
      width: w,
      child: active
          ? Obx(() => _nodeWidget(m, size, active))
          : _nodeWidget(m, size, active),
    );
  }

  Widget _nodeWidget(PlMilestone m, double size, bool active) {
    return PlTrailNode(
      icon: m.icon,
      size: size,
      label: '${m.number} · ${m.title}',
      caption: active ? '${controller.completedCount} / 4' : null,
      progress: active ? controller.completedCount / 4 : null,
      look: switch (m.status) {
        PlNodeStatus.done => PlNodeLook.done,
        PlNodeStatus.skipped => PlNodeLook.skipped,
        PlNodeStatus.active => PlNodeLook.current,
        PlNodeStatus.locked =>
          m.isFinale ? PlNodeLook.finale : PlNodeLook.locked,
      },
      onTap: switch (m.status) {
        PlNodeStatus.active => controller.openMilestone,
        PlNodeStatus.locked => () => setState(() => _lockedToast = m),
        _ => null,
      },
    );
  }
}
