import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/redesign_arrow_button.dart';
import '../../../core/widgets/redesign_surface.dart';
import '../../home/redesign/widgets/home_skill_tiles.dart';

/// Redesigned Practice Hub with the CILS and CEFR exam cards.
class PracticeHubRedesignView extends StatelessWidget {
  const PracticeHubRedesignView({super.key});

  /// Colors of the header above this page, which blends into the page.
  static const Gradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFE5F8DB), Color(0xFFE0F8D2)],
  );

  /// Used until the exams have their own screens.
  void _openComingSoon(String title) =>
      unawaited(Get.to<void>(() => ComingSoonView(title: title)));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFE0F8D2),
            Color(0xFFE0F8D2),
            Color(0xFFE5F7DA),
            Color(0xFFF0F8EB),
            RedesignColors.background,
            RedesignColors.background,
          ],
          stops: <double>[0, 0.11, 0.25, 0.39, 0.53, 1],
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 8.w, 20.w, 20.w),
        child: Column(
          children: <Widget>[
            _ExamCard(
              title: 'hr_cils_exam'.tr,
              subtitle: 'hr_cils_exam_subtitle'.tr,
              actionLabel: 'hr_start_cils_exam'.tr,
              icon: Icons.verified_rounded,
              image: 'assets/decor_png/practice_cils_exam.png',
              style: _ExamCardStyle.cils,
              onTap: () => _openComingSoon('hr_cils_exam'.tr),
            ),
            SizedBox(height: 11.w),
            _ExamCard(
              title: 'hr_cefr_test'.tr,
              subtitle: 'hr_cefr_test_subtitle'.tr,
              actionLabel: 'hr_start_level_test'.tr,
              icon: Icons.quiz_rounded,
              image: 'assets/decor_png/practice_cefr_test.png',
              style: _ExamCardStyle.cefr,
              onTap: () => _openComingSoon('hr_cefr_test'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamCardStyle {
  const _ExamCardStyle({
    required this.cardColors,
    required this.edgeColor,
    required this.iconColors,
    required this.titleColor,
    required this.subtitleColor,
    required this.panelColor,
    required this.panelBorderColor,
    required this.buttonColors,
    required this.buttonEdgeColor,
  });

  static const _ExamCardStyle cils = _ExamCardStyle(
    cardColors: <Color>[
      Color(0xFFC5F7A7),
      Color(0xFFF1FDE3),
      Color(0xFFE4FCEA),
    ],
    edgeColor: Color(0xFF92D96A),
    iconColors: <Color>[Color(0xFF7CC91B), Color(0xFF1FA34A)],
    titleColor: Color(0xFF1E4F00),
    subtitleColor: Color(0xFF35720C),
    panelColor: Color(0xFFF1F8E8),
    panelBorderColor: Color(0xFFC4EA8D),
    buttonColors: <Color>[Color(0xFF296800), Color(0xFF1E4F00)],
    buttonEdgeColor: Color(0xFF173D00),
  );

  static const _ExamCardStyle cefr = _ExamCardStyle(
    cardColors: <Color>[
      Color(0xFFD8FAE9),
      Color(0xFFF0FDFA),
      Color(0xFFEEFDFD),
    ],
    edgeColor: Color(0xFF6EE7B7),
    iconColors: <Color>[Color(0xFF10B981), Color(0xFF14B8A6)],
    titleColor: Color(0xFF022C22),
    subtitleColor: Color(0xFF2B716C),
    panelColor: Color(0xFFE8F8F2),
    panelBorderColor: Color(0xFFC2F7E0),
    buttonColors: <Color>[Color(0xFF047857), Color(0xFF0F766E)],
    buttonEdgeColor: Color(0xFF064E3B),
  );

  final List<Color> cardColors;
  final Color edgeColor;
  final List<Color> iconColors;
  final Color titleColor;
  final Color subtitleColor;
  final Color panelColor;
  final Color panelBorderColor;
  final List<Color> buttonColors;
  final Color buttonEdgeColor;
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.image,
    required this.style,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final String image;
  final _ExamCardStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 44,
      edgeColor: style.edgeColor,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: style.cardColors,
      ),
      glow: Colors.black.withValues(alpha: 0.05),
      padding: EdgeInsets.fromLTRB(23.w, 22.w, 23.w, 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              HomeGradientIcon(icon: icon, colors: style.iconColors, size: 48),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 21.sp,
                        height: 1.3,
                        letterSpacing: -0.6,
                        fontWeight: FontWeight.w700,
                        color: style.titleColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        height: 1.35,
                        letterSpacing: 0.2,
                        color: style.subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.w),
          Container(
            height: 144.w,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.w),
              border: Border.all(color: style.panelBorderColor),
            ),
            decoration: BoxDecoration(
              color: style.panelColor,
              borderRadius: BorderRadius.circular(24.w),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              image,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          SizedBox(height: 28.w),
          RedesignArrowButton(
            label: actionLabel,
            colors: style.buttonColors,
            edgeColor: style.buttonEdgeColor,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
