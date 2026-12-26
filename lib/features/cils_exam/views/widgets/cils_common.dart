import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../cefr_test/cefr_style.dart';
import '../../../cefr_test/views/widgets/cefr_common.dart';
import '../../controllers/cils_exam_controller.dart';
import '../../data/cils_dummy_data.dart';

export '../../../cefr_test/cefr_style.dart';
export '../../../cefr_test/views/widgets/cefr_common.dart';

/// Gets the CILS controller, creating it if a screen was opened directly.
CilsExamController cilsCtrl() =>
    cefrFind<CilsExamController>(CilsExamController.new);

const Color cilsBlueIcon = Color(0xFF4DA3E8);

/// Light-blue rounded icon box used on the green hero cards.
class CilsHeroIcon extends StatelessWidget {
  const CilsHeroIcon(this.icon, {super.key, this.size = 34});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: plChunky(
        fill: cilsBlueIcon,
        border: const Color(0xFF2F82C8),
        shadow: const Color(0xFF2F82C8),
        radius: size * 0.3,
        depth: 2,
      ),
      child: Icon(icon, size: (size * 0.55).sp, color: Colors.white),
    );
  }
}

/// Round tinted icon for one of the four CILS sections.
class CilsSectionIcon extends StatelessWidget {
  const CilsSectionIcon(
    this.section, {
    super.key,
    this.size = 30,
    this.muted = false,
    this.solid = false,
  });

  final CilsSection section;
  final double size;
  final bool muted;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final Color fill = muted
        ? PlColors.chip
        : solid
        ? section.solid
        : section.tone.fill;
    final Color fg = muted
        ? PlColors.faintText
        : solid
        ? Colors.white
        : section.tone.text;
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: muted ? PlColors.border : section.tone.border,
          width: 1.2,
        ),
      ),
      child: Icon(section.icon, size: (size * 0.52).sp, color: fg),
    );
  }
}

/// Orange countdown pill ("18:42") in the runner header.
class CilsTimerPill extends StatelessWidget {
  const CilsTimerPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: PlColors.peach,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: PlColors.peachBorder, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.timer_rounded, size: 12.sp, color: PlColors.brown),
          SizedBox(width: 3.w),
          Text(text, style: PlText.label(color: PlColors.brown, size: 10)),
        ],
      ),
    );
  }
}

/// Two-option pill switcher ("Prova 1 · Dialoghi" | "Prova 2 · Annunci").
class CilsSegmentTabs extends StatelessWidget {
  const CilsSegmentTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onTap,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: plChunky(radius: 30, depth: 2),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 30.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? PlColors.darkGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.w),
                      child: Text(
                        labels[i],
                        style: PlText.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: i == index ? Colors.white : PlColors.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "2 risposte su 6 · RISPOSTE SALVATE" row with a thin progress bar.
class CilsProgressRow extends StatelessWidget {
  const CilsProgressRow({
    super.key,
    required this.label,
    required this.value,
    this.saved = 'RISPOSTE SALVATE',
  });

  final String label;
  final double value;
  final String saved;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: PlText.caption(size: 10))),
            CefrToneChip(
              saved,
              icon: Icons.check_circle_rounded,
              size: 8.5,
              bordered: true,
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 5.h,
            backgroundColor: PlColors.track,
            color: PlColors.darkGreen,
          ),
        ),
      ],
    );
  }
}

/// Green instruction card at the top of every runner part.
class CilsInstructionCard extends StatelessWidget {
  const CilsInstructionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.eyebrow,
    this.trailing,
    this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? eyebrow;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CefrHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CilsHeroIcon(icon, size: 30),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (eyebrow != null)
                      Text(
                        eyebrow!,
                        style: PlText.label(color: PlColors.limeSoft, size: 8),
                      ),
                    Text(
                      title,
                      style: PlText.body(
                        size: 14,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            body,
            style: PlText.body(size: 11, color: Colors.white, height: 1.4),
          ),
          if (child != null) ...<Widget>[SizedBox(height: 10.h), child!],
        ],
      ),
    );
  }
}

/// White card with a numbered question header.
class CilsQuestionCard extends StatelessWidget {
  const CilsQuestionCard({
    super.key,
    required this.number,
    required this.prompt,
    required this.child,
    this.tone = CefrTone.green,
    this.highlight = false,
    this.badge,
  });

  final int number;
  final String prompt;
  final Widget child;
  final CefrTone tone;
  final bool highlight;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        fill: Colors.white,
        border: highlight ? CefrColors.yellow : PlColors.border,
        shadow: highlight ? CefrColors.yellowShadow : PlColors.borderShadow,
        radius: 18,
        depth: 3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (badge != null) ...<Widget>[
            CefrToneChip(
              badge!,
              tone: CefrTone.yellow,
              icon: Icons.graphic_eq_rounded,
              size: 8.5,
            ),
            SizedBox(height: 6.h),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CilsNumberDot(number, tone: tone),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  prompt,
                  style: PlText.body(size: 12, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }
}

class CilsNumberDot extends StatelessWidget {
  const CilsNumberDot(this.number, {super.key, this.tone = CefrTone.green});

  final int number;
  final CefrTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.fill,
        shape: BoxShape.circle,
        border: Border.all(color: tone.border),
      ),
      child: Text('$number', style: PlText.label(color: tone.text, size: 9)),
    );
  }
}

/// Lettered answer row: "A  otto e trenta del mattino  ✓".
class CilsOptionRow extends StatelessWidget {
  const CilsOptionRow({
    super.key,
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: CefrSelectTile(
        selected: selected,
        onTap: onTap,
        radius: 12,
        minHeight: 36,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 7.h),
        child: Row(
          children: <Widget>[
            CilsLetter(letter, selected: selected),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                text,
                style: PlText.body(
                  size: 11.5,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                size: 17.sp,
                color: PlColors.darkGreen,
              ),
          ],
        ),
      ),
    );
  }
}

class CilsLetter extends StatelessWidget {
  const CilsLetter(this.letter, {super.key, this.selected = false});

  final String letter;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? PlColors.darkGreen : Colors.white,
        border: Border.all(
          color: selected ? PlColors.darkGreen : PlColors.border,
        ),
      ),
      child: Text(
        letter,
        style: PlText.label(
          color: selected ? Colors.white : PlColors.mutedText,
          size: 9,
        ),
      ),
    );
  }
}

class CilsFooterNote extends StatelessWidget {
  const CilsFooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Text(
        CilsDummyData.footer,
        textAlign: TextAlign.center,
        style: PlText.caption(size: 10),
      ),
    );
  }
}

/// Yellow "Upgrade" pill.
class CilsUpgradePill extends StatelessWidget {
  const CilsUpgradePill({super.key, required this.onTap, this.dark = false});

  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: onTap,
      depth: 2,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: plChunky(
          fill: dark ? PlColors.darkGreen : CefrColors.yellow,
          border: dark ? PlColors.darkGreenShadow : CefrColors.yellowShadow,
          shadow: dark ? PlColors.darkGreenShadow : CefrColors.yellowShadow,
          radius: 20,
          depth: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!dark) ...<Widget>[
              Icon(
                Icons.workspace_premium_rounded,
                size: 12.sp,
                color: PlColors.brown,
              ),
              SizedBox(width: 3.w),
            ],
            Text(
              'Upgrade',
              style: PlText.body(
                size: 11,
                weight: FontWeight.w800,
                color: dark ? Colors.white : PlColors.brown,
              ),
            ),
            if (dark) ...<Widget>[
              SizedBox(width: 4.w),
              Icon(
                Icons.arrow_forward_rounded,
                size: 13.sp,
                color: Colors.white,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// White modal card used by every CILS popup.
class CilsDialogCard extends StatelessWidget {
  const CilsDialogCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 24.h),
      child: Container(
        padding: padding ?? EdgeInsets.all(16.w),
        decoration: plChunky(radius: 24, depth: 5),
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

class CilsCloseButton extends StatelessWidget {
  const CilsCloseButton({super.key, this.light = false});

  final bool light;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: Get.back,
      child: Container(
        width: 26.w,
        height: 26.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: light ? Colors.white.withValues(alpha: 0.15) : Colors.white,
          border: Border.all(
            color: light ? Colors.white54 : PlColors.border,
            width: 1.2,
          ),
        ),
        child: Icon(
          Icons.close_rounded,
          size: 15.sp,
          color: light ? Colors.white : PlColors.text,
        ),
      ),
    );
  }
}

/// Green check list row used in popups.
class CilsCheckLine extends StatelessWidget {
  const CilsCheckLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.check_circle_rounded,
            size: 15.sp,
            color: PlColors.darkGreen,
          ),
          SizedBox(width: 7.w),
          Expanded(child: Text(text, style: PlText.body(size: 11))),
        ],
      ),
    );
  }
}

// Popups ------------------------------------------------------------------

/// "Free limit reached · Unlock Full CILS A2 Access" popup.
void showCilsUpgradePopup() {
  final CilsExamController c = cilsCtrl();
  Get.dialog<void>(
    CilsDialogCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const CefrYellowBadge(size: 38),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'FREE LIMIT REACHED',
                      style: PlText.label(color: PlColors.brown, size: 8.5),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Unlock Full CILS A2 Access',
                      style: PlText.title(size: 16),
                    ),
                  ],
                ),
              ),
              const CilsCloseButton(),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'You have used all 3 free module attempts. Upgrade to CILS A2 Pro to '
            'unlock Reading, Writing, Speaking, and full timed mock exams.',
            style: PlText.body(size: 11.5, color: PlColors.mutedText),
          ),
          SizedBox(height: 12.h),
          const CilsCheckLine(
            'Unlimited attempts across all 4 CILS A2 modules',
          ),
          const CilsCheckLine('AI rubric scoring for Writing & Speaking tasks'),
          const CilsCheckLine('Full 100-point timed Exam Summit simulations'),
          SizedBox(height: 8.h),
          PlButton(
            label: 'Upgrade to CILS A2 Pro',
            height: 44,
            onTap: () {
              Get.back<void>();
              c.openPackages();
            },
          ),
        ],
      ),
    ),
  );
}

class _TipsCopy {
  const _TipsCopy({
    required this.guide,
    required this.title,
    required this.tabs,
    required this.modeTitle,
    required this.modeBody,
    required this.rulesTitle,
    required this.rules,
    required this.quickTitle,
    required this.ready,
    required this.steps,
    required this.next,
    required this.back,
    required this.done,
  });

  final String guide;
  final String title;
  final List<String> tabs;
  final String modeTitle;
  final String modeBody;
  final String rulesTitle;
  final List<String> rules;
  final String quickTitle;
  final String ready;
  final List<String> steps;
  final List<String> next;
  final String back;
  final String done;
}

const _TipsCopy _tipsEn = _TipsCopy(
  guide: 'CILS A2 GUIDE',
  title: 'Tips & Walkthrough',
  tabs: <String>['Modes', 'Quick Tips', 'Walkthrough'],
  modeTitle: 'Full Simulation',
  modeBody: 'Complete all 4 CILS A2 sections in official order.',
  rulesTitle: 'Key Exam Rules',
  rules: <String>[
    'Section timers start only when you enter that runner and auto-save continuously.',
    'Listening tracks play once only. No rewinding or forwarding. Listen carefully.',
    'Listening & Reading score immediately; Writing & Oral queue for rubric review.',
  ],
  quickTitle: '2-Step Quick Start',
  ready: 'Ready in 10s',
  steps: <String>[
    'Pick CILS A2 Assessment in the top green card.',
    'Tap the bottom green action button to launch your session.',
  ],
  next: <String>['Next: Quick Tips', 'Next: Walkthrough'],
  back: 'Back',
  done: 'Got it',
);

const _TipsCopy _tipsBn = _TipsCopy(
  guide: 'CILS A2 নির্দেশিকা',
  title: 'টিপস ও গাইড',
  tabs: <String>['মোডসমূহ', 'দ্রুত টিপস', 'গাইড'],
  modeTitle: 'পূর্ণ সিমুলেশন',
  modeBody: 'সরকারি ক্রম অনুসারে CILS A2-এর ৪টি অংশই সম্পন্ন করুন।',
  rulesTitle: 'পরীক্ষার মূল নিয়মাবলি',
  rules: <String>[
    'সেকশন টাইমার কেবল আপনি সেই রানারে প্রবেশ করলে শুরু হয় এবং স্বয়ংক্রিয়ভাবে সেভ হতে থাকে।',
    'লিসেনিং ট্র্যাক একবারই বাজবে। পিছনে বা সামনে টানা যাবে না, মনোযোগ দিয়ে শুনুন।',
    'লিসেনিং ও রিডিং সঙ্গে সঙ্গে স্কোর হয়; রাইটিং ও ওরাল রুব্রিক মূল্যায়নের জন্য অপেক্ষমাণ থাকে।',
  ],
  quickTitle: 'দুই ধাপে দ্রুত শুরু',
  ready: '১০ সেকেন্ডে প্রস্তুত',
  steps: <String>[
    'শীর্ষে থাকা সবুজ কার্ড থেকে ‘CILS A2 অ্যাসেসমেন্ট’ বেছে নিন।',
    'আপনার সেশন শুরু করতে নিচের সবুজ বাটনে ট্যাপ করুন।',
  ],
  next: <String>['পরবর্তী: দ্রুত টিপস', 'পরবর্তী: গাইড'],
  back: 'পিছনে',
  done: 'বুঝেছি',
);

/// "Tips & Walkthrough" overlay with Modes / Quick Tips / Walkthrough steps
/// and an English ↔ Bengali toggle.
void showCilsTips() {
  final CilsExamController c = cilsCtrl();
  c.tipsStep.value = 0;
  Get.dialog<void>(
    Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Obx(() {
        final _TipsCopy t = c.bengali.value ? _tipsBn : _tipsEn;
        final int step = c.tipsStep.value;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: plChunky(
            border: PlColors.paleGreenBorder,
            shadow: PlColors.paleGreenBorder,
            radius: 22,
            depth: 5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _GuideHeader(
                eyebrow: t.guide,
                title: t.title,
                icon: Icons.lightbulb_rounded,
                language: c.bengali.value ? 'EN' : 'বাংলা',
                onLanguage: () => c.bengali.toggle(),
              ),
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  children: <Widget>[
                    _TipsTabs(
                      labels: t.tabs,
                      index: step,
                      onTap: (int i) => c.tipsStep.value = i,
                    ),
                    SizedBox(height: 10.h),
                    switch (step) {
                      0 => _TipsBox(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _RoundIcon(Icons.timer_rounded),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    t.modeTitle,
                                    style: PlText.body(
                                      size: 12,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    t.modeBody,
                                    style: PlText.body(
                                      size: 11,
                                      color: PlColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      1 => _TipsBox(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const _RoundIcon(Icons.lightbulb_rounded),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    t.rulesTitle,
                                    style: PlText.body(
                                      size: 12,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Divider(
                              height: 16.h,
                              color: PlColors.paleGreenBorder,
                            ),
                            for (final String r in t.rules) CilsCheckLine(r),
                          ],
                        ),
                      ),
                      _ => _TipsBox(
                        neutral: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    t.quickTitle,
                                    style: PlText.body(
                                      size: 12,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                CefrToneChip(t.ready, size: 8.5),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            for (int i = 0; i < t.steps.length; i++)
                              Padding(
                                padding: EdgeInsets.only(bottom: 6.h),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      width: 16.w,
                                      height: 16.w,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: PlColors.darkGreen,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: PlText.label(
                                          color: Colors.white,
                                          size: 8,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 7.w),
                                    Expanded(
                                      child: Text(
                                        t.steps[i],
                                        style: PlText.body(size: 11),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    },
                    SizedBox(height: 12.h),
                    Row(
                      children: <Widget>[
                        if (step > 0) ...<Widget>[
                          SizedBox(
                            width: 70.w,
                            child: PlButton(
                              label: t.back,
                              icon: null,
                              height: 40,
                              style: PlButtonStyle.outline,
                              onTap: () => c.tipsStep.value--,
                            ),
                          ),
                          SizedBox(width: 8.w),
                        ],
                        Expanded(
                          child: PlButton(
                            label: step < 2 ? t.next[step] : t.done,
                            icon: step < 2
                                ? Icons.arrow_forward_rounded
                                : Icons.check_rounded,
                            height: 40,
                            onTap: step < 2
                                ? () => c.tipsStep.value++
                                : () => Get.back<void>(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    ),
  );
}

/// "Briefing & Readiness" modal shown before the exam starts.
void showCilsBriefing({int from = 0}) {
  final CilsExamController c = cilsCtrl();
  Get.dialog<void>(
    Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Obx(() {
        final _TipsCopy t = c.bengali.value ? _tipsBn : _tipsEn;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: plChunky(
            border: PlColors.paleGreenBorder,
            shadow: PlColors.paleGreenBorder,
            radius: 22,
            depth: 5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _GuideHeader(
                eyebrow: c.bengali.value
                    ? 'CILS A2 নির্দেশিকা'
                    : 'CILS A2 GUIDELINES',
                title: c.bengali.value
                    ? 'ব্রিফিং ও প্রস্তুতি'
                    : 'Briefing & Readiness',
                icon: Icons.info_rounded,
                language: c.bengali.value ? 'EN' : 'বাংলা',
                onLanguage: () => c.bengali.toggle(),
              ),
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  children: <Widget>[
                    _TipsBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const _RoundIcon(Icons.menu_book_rounded),
                              SizedBox(width: 8.w),
                              Text(
                                c.bengali.value
                                    ? 'পরীক্ষার নির্দেশাবলি'
                                    : 'Exam Instructions',
                                style: PlText.body(
                                  size: 12,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Divider(
                            height: 16.h,
                            color: PlColors.paleGreenBorder,
                          ),
                          for (final String r in t.rules) CilsCheckLine(r),
                        ],
                      ),
                    ),
                    SizedBox(height: 12.h),
                    PlButton(
                      label: c.bengali.value
                          ? 'পরীক্ষা শুরু করুন'
                          : 'Start Exam',
                      height: 42,
                      onTap: () {
                        Get.back<void>();
                        c.startExam(from: from);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    ),
  );
}

/// Section transition checkpoint shown between runner sections.
void showCilsCheckpoint() {
  final CilsExamController c = cilsCtrl();
  final int done = c.section.value + 1;
  final bool toOral = done == 3;
  final CilsSection next = CilsDummyData.sections[done.clamp(0, 3)];
  final String clock = switch (done) {
    1 => '00:00',
    2 => '15:00',
    _ => '02:00',
  };
  final String pause = switch (done) {
    1 => 'Pausa di 10 secondi',
    2 => 'Pausa di 15 minuti',
    _ => next.title,
  };
  final String pauseSub = switch (done) {
    1 => 'Prenditi un attimo prima di iniziare la Lettura',
    2 => 'Prenditi un momento prima di iniziare la Scrittura',
    _ =>
      'Circa 10 minuti · 2 prove · con l’esaminatore AI\nHai 2 minuti per leggere '
          'le istruzioni, poi l’orale inizia in automatico.',
  };
  Get.dialog<void>(
    CilsDialogCard(
      padding: EdgeInsets.all(12.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 22.w,
                height: 22.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: CefrColors.greenBar,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 14.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'TENTATIVO 1',
                  style: PlText.label(color: PlColors.mutedText, size: 8.5),
                ),
              ),
              const CilsCloseButton(),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: plChunky(
              fill: CefrColors.paleCard,
              border: PlColors.paleGreenBorder,
              shadow: PlColors.paleGreenBorder,
              radius: 16,
              depth: 2,
            ),
            child: Column(
              children: <Widget>[
                if (toOral) ...<Widget>[
                  CefrToneChip(
                    'PROSSIMA · SEZIONE 4 DI 4 · ULTIMA',
                    size: 8,
                    bordered: true,
                  ),
                  SizedBox(height: 8.h),
                ],
                Container(
                  width: 66.w,
                  height: 66.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: PlColors.darkGreen, width: 3),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(clock, style: PlText.title(size: 15)),
                      Text(
                        toOral ? 'AVVIO' : 'PAUSA',
                        style: PlText.label(color: PlColors.mutedText, size: 7),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  pause,
                  style: PlText.body(size: 13, weight: FontWeight.w800),
                ),
                SizedBox(height: 2.h),
                Text(
                  pauseSub,
                  textAlign: TextAlign.center,
                  style: PlText.caption(size: 10),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          _StepperCard(done: done),
          SizedBox(height: 8.h),
          if (toOral) const _OralHowTo() else _NextSectionCard(next, done + 1),
          SizedBox(height: 10.h),
          PlButton(
            label: 'Inizia la prova ${toOral ? 'Orale' : 'di ${next.name}'}',
            height: 42,
            onTap: () {
              Get.back<void>();
              c.nextSection();
            },
          ),
          if (done > 1) ...<Widget>[
            SizedBox(height: 8.h),
            PlButton(
              label: 'Salta questa sezione',
              style: PlButtonStyle.outline,
              leadingIcon: Icons.skip_next_rounded,
              icon: null,
              height: 36,
              onTap: () {
                Get.back<void>();
                c.nextSection();
                c.nextSection();
              },
            ),
          ],
        ],
      ),
    ),
    barrierDismissible: false,
  );
}

class _StepperCard extends StatelessWidget {
  const _StepperCard({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) {
    const List<String> names = <String>[
      'Ascolto',
      'Lettura',
      'Scrittura',
      'Orale',
    ];
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: plChunky(radius: 14, depth: 2),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.check_circle_rounded,
                size: 12.sp,
                color: PlColors.darkGreen,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  '$done DI 4 COMPLETATE',
                  style: PlText.label(color: PlColors.darkGreen, size: 8),
                ),
              ),
              Text(
                'PROSSIMA: ${names[done.clamp(0, 3)].toUpperCase()}',
                style: PlText.label(color: PlColors.mutedText, size: 8),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: <Widget>[
              for (int i = 0; i < 4; i++) ...<Widget>[
                Expanded(
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 22.w,
                        height: 22.w,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < done
                              ? CefrColors.greenBar
                              : i == done
                              ? PlColors.brown
                              : Colors.white,
                          border: Border.all(
                            color: i <= done
                                ? Colors.transparent
                                : PlColors.border,
                          ),
                        ),
                        child: i < done
                            ? Icon(
                                Icons.check_rounded,
                                size: 13.sp,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: PlText.label(
                                  color: i == done
                                      ? Colors.white
                                      : PlColors.mutedText,
                                  size: 9,
                                ),
                              ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        names[i],
                        style: PlText.caption(
                          size: 8.5,
                          color: i == done ? PlColors.brown : PlColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NextSectionCard extends StatelessWidget {
  const _NextSectionCard(this.section, this.number);

  final CilsSection section;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: plChunky(
        fill: const Color(0xFFFFFBF3),
        border: CefrColors.yellow,
        shadow: CefrColors.yellowShadow,
        radius: 14,
        depth: 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CilsSectionIcon(section, size: 28, solid: true),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PROSSIMA · $number/4',
                      style: PlText.label(color: PlColors.brown, size: 7.5),
                    ),
                    Text(
                      section.name,
                      style: PlText.body(size: 13, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: PlColors.brown,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${section.minutes} min',
                  style: PlText.label(color: Colors.white, size: 8.5),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 5.w,
            runSpacing: 5.h,
            children: <Widget>[
              const PlPill('2 Prove'),
              PlPill(section.questions),
              PlPill(section.kind),
            ],
          ),
        ],
      ),
    );
  }
}

class _OralHowTo extends StatelessWidget {
  const _OralHowTo();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: plChunky(
        fill: const Color(0xFFFFFBF3),
        border: CefrColors.yellow,
        shadow: CefrColors.yellowShadow,
        radius: 14,
        depth: 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26.w,
                height: 26.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: PlColors.orange,
                ),
                child: Icon(
                  Icons.record_voice_over_rounded,
                  size: 14.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Come funziona l’orale',
                  style: PlText.body(size: 12.5, weight: FontWeight.w800),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: PlColors.brown,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '~10 min',
                  style: PlText.label(color: Colors.white, size: 8.5),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          for (int i = 0; i < CilsDummyData.oralHowTo.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CilsNumberDot(i + 1),
                  SizedBox(width: 7.w),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: CilsDummyData.oralHowTo[i].$1,
                            style: PlText.body(
                              size: 10.5,
                              weight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(
                            text: CilsDummyData.oralHowTo[i].$2,
                            style: PlText.body(size: 10.5),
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

class _GuideHeader extends StatelessWidget {
  const _GuideHeader({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.language,
    required this.onLanguage,
  });

  final String eyebrow;
  final String title;
  final IconData icon;
  final String language;
  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
      color: CefrColors.heroTop,
      child: Row(
        children: <Widget>[
          CilsHeroIcon(icon, size: 30),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  eyebrow,
                  style: PlText.label(color: PlColors.limeSoft, size: 7.5),
                ),
                Text(
                  title,
                  style: PlText.body(
                    size: 13,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onLanguage,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.white54),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.translate_rounded,
                    size: 11.sp,
                    color: Colors.white,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    language,
                    style: PlText.label(color: Colors.white, size: 8.5),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 6.w),
          const CilsCloseButton(light: true),
        ],
      ),
    );
  }
}

class _TipsTabs extends StatelessWidget {
  const _TipsTabs({
    required this.labels,
    required this.index,
    required this.onTap,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) =>
      CilsSegmentTabs(labels: labels, index: index, onTap: onTap);
}

class _TipsBox extends StatelessWidget {
  const _TipsBox({required this.child, this.neutral = false});

  final Widget child;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        fill: neutral ? const Color(0xFFF7F7F5) : CefrColors.paleCard,
        border: neutral ? PlColors.border : PlColors.paleGreenBorder,
        shadow: neutral ? PlColors.borderShadow : PlColors.paleGreenBorder,
        radius: 14,
        depth: 2,
      ),
      child: child,
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CefrColors.yellowSoft,
        border: Border.all(color: CefrColors.yellow),
      ),
      child: Icon(icon, size: 13.sp, color: PlColors.brown),
    );
  }
}
