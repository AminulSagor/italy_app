import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../data/cefr_dummy_data.dart';
import 'widgets/cefr_common.dart';

/// "Discover your Italian level" – free trial status + what we check.
class CefrHomeView extends StatelessWidget {
  const CefrHomeView({super.key});

  CefrTestController get c => cefrFind(CefrTestController.new);

  @override
  Widget build(BuildContext context) {
    final CefrTestController controller = c;
    return Obx(() {
      final bool limit = controller.limitReached;
      return CefrScaffold(
        top: const CefrTopBar(title: CefrDummyData.headerLevel),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _Hero(),
            SizedBox(height: 18.h),
            Text('Discover your Italian level', style: PlText.title(size: 19)),
            SizedBox(height: 12.h),
            _TrialCard(controller: controller),
            SizedBox(height: 18.h),
            Text(
              'What we’ll check',
              style: PlText.body(size: 13, weight: FontWeight.w800),
            ),
            SizedBox(height: 10.h),
            const _CheckRow(
              icon: Icons.menu_book_rounded,
              tone: CefrTone.yellow,
              title: 'Vocabulary',
              subtitle: 'Everyday phrases',
            ),
            const _CheckRow(
              icon: Icons.spellcheck_rounded,
              tone: CefrTone.blue,
              title: 'Grammar',
              subtitle: 'Verbs & articles',
            ),
            const _CheckRow(
              icon: Icons.account_tree_rounded,
              tone: CefrTone.purple,
              title: 'Language structure',
              subtitle: 'Sentence order',
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (limit)
              PlButton(
                label: 'Unlock Unlimited Level Tests',
                leadingIcon: Icons.lock_outline_rounded,
                onTap: () => showCefrUpgradeDialog(context, controller),
              )
            else
              PlButton(
                label: 'Start Level Test',
                onTap: controller.openLevelTestIntro,
              ),
            SizedBox(height: 6.h),
            Text(
              controller.isPro.value
                  ? 'Pro active · Unlimited level tests'
                  : limit
                  ? '${controller.trialLimit} of ${controller.trialLimit} free level tests completed · Upgrade to continue'
                  : 'Free trial active · ${controller.trialsLeft} of ${controller.trialLimit} level tests remaining',
              textAlign: TextAlign.center,
              style: PlText.caption(size: 10),
            ),
          ],
        ),
      );
    });
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return CefrHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ITALIAN DIAGNOSTIC',
            style: PlText.label(color: PlColors.limeSoft, size: 9),
          ),
          SizedBox(height: 4.h),
          Text(
            'Placement Assessment Tests',
            style: PlText.title(color: Colors.white, size: 19),
          ),
          SizedBox(height: 4.h),
          Text(
            'Pinpoint your Italian speaking, vocabulary & grammar level.',
            style: PlText.caption(color: PlColors.limeSoft, size: 11),
          ),
          SizedBox(height: 12.h),
          Row(
            children: <Widget>[
              _HeroPill(
                icon: Icons.schedule_rounded,
                text: '8–10 mins',
                dark: true,
              ),
              SizedBox(width: 8.w),
              _HeroPill(icon: Icons.emoji_events_outlined, text: 'CEFR A0–B1'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.text, this.dark = false});

  final IconData icon;
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color fg = dark ? PlColors.limeSoft : PlColors.darkGreen;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: dark ? Colors.black.withValues(alpha: 0.18) : PlColors.limeSoft,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: dark
              ? PlColors.limeSoft.withValues(alpha: 0.5)
              : PlColors.lime,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12.sp, color: fg),
          SizedBox(width: 4.w),
          Text(text, style: PlText.label(color: fg, size: 10)),
        ],
      ),
    );
  }
}

class _TrialCard extends StatelessWidget {
  const _TrialCard({required this.controller});

  final CefrTestController controller;

  @override
  Widget build(BuildContext context) {
    final bool limit = controller.limitReached;
    final bool pro = controller.isPro.value;
    final int used = controller.trialsUsed.value;
    final int total = controller.trialLimit;
    final Color accent = limit ? PlColors.orange : CefrColors.greenBar;

    return GestureDetector(
      onTap: controller.toggleTrialDemo,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: plChunky(
          fill: limit ? const Color(0xFFFFF8EE) : CefrColors.paleCard,
          border: limit ? PlColors.peachBorder : PlColors.paleGreenBorder,
          shadow: limit ? PlColors.peachBorder : PlColors.paleGreenBorder,
          radius: 16,
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                CefrIconBox(
                  Icons.workspace_premium_outlined,
                  tone: limit ? CefrTone.peach : CefrTone.green,
                  size: 32,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              pro ? 'Pro Pass' : 'Free Trial Tests',
                              overflow: TextOverflow.ellipsis,
                              style: PlText.body(
                                size: 12.5,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          CefrToneChip(
                            pro
                                ? 'UNLIMITED'
                                : '${controller.trialsLeft} / $total LEFT',
                            tone: limit ? CefrTone.red : CefrTone.green,
                            size: 8,
                            bordered: true,
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        pro
                            ? 'Unlimited CEFR checks · Pro active'
                            : limit
                            ? '$used/$total used · Limit reached'
                            : '$used/$total used · Free trial active',
                        style: PlText.caption(size: 10),
                      ),
                    ],
                  ),
                ),
                if (!pro)
                  PlPressable(
                    onTap: controller.openPackages,
                    depth: 2,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: plChunky(
                        fill: CefrColors.yellow,
                        border: CefrColors.yellowShadow,
                        shadow: CefrColors.yellowShadow,
                        radius: 20,
                        depth: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.bolt_rounded,
                            size: 12.sp,
                            color: PlColors.brown,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Upgrade',
                            style: PlText.label(
                              color: PlColors.brown,
                              size: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: <Widget>[
                for (int i = 0; i < total; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: 4.w),
                  Expanded(
                    child: Container(
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: pro || i < used
                            ? (limit && i >= total - 2 ? PlColors.red : accent)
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

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final CefrTone tone;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: plChunky(
          fill: CefrColors.paleCard,
          border: CefrColors.greenBar,
          shadow: PlColors.paleGreenBorder,
          radius: 16,
        ),
        child: Row(
          children: <Widget>[
            CefrIconBox(icon, tone: tone, size: 32),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: PlText.body(size: 12.5, weight: FontWeight.w800),
                  ),
                  Text(subtitle, style: PlText.caption(size: 10)),
                ],
              ),
            ),
            Icon(
              Icons.check_circle_rounded,
              size: 18.sp,
              color: PlColors.darkGreen,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Unlock Unlimited Level Tests" popup shown when the free trial is used up.
void showCefrUpgradeDialog(
  BuildContext context,
  CefrTestController controller,
) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (BuildContext context) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
        decoration: plChunky(
          fill: PlColors.darkGreen,
          border: PlColors.lime,
          shadow: PlColors.limeShadow,
          radius: 22,
          depth: 5,
          borderWidth: 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const CefrYellowBadge(size: 36),
                const Spacer(),
                GestureDetector(
                  onTap: Get.back,
                  child: Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              'Unlock Unlimited Level Tests',
              style: PlText.title(color: Colors.white, size: 18),
            ),
            SizedBox(height: 6.h),
            Text(
              'Upgrade to Pro for unlimited CEFR checks and full AI speaking feedback.',
              style: PlText.body(color: PlColors.limeSoft, size: 12),
            ),
            SizedBox(height: 16.h),
            PlPressable(
              onTap: () {
                Get.back<void>();
                controller.openPackages();
              },
              child: Container(
                height: 46.h,
                decoration: plChunky(
                  fill: CefrColors.yellow,
                  border: CefrColors.yellowShadow,
                  shadow: CefrColors.yellowShadow,
                  radius: 40,
                  depth: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      'Upgrade to Pro',
                      style: PlText.body(
                        color: PlColors.deepText,
                        size: 14,
                        weight: FontWeight.w800,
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
            SizedBox(height: 10.h),
            Center(
              child: TextButton(
                onPressed: Get.back,
                child: Text(
                  'Maybe later',
                  style: PlText.body(
                    color: Colors.white,
                    size: 12,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
