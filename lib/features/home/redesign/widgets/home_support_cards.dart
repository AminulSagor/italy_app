import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/redesign_surface.dart';
import '../../models/home_models.dart';
import 'home_skill_tiles.dart';

class HomeChallengesTile extends StatelessWidget {
  const HomeChallengesTile({
    required this.challenges,
    required this.onTap,
    super.key,
  });

  final HomeDailyChallengesModel challenges;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 32,
      edgeColor: const Color(0xFFFBCFE8),
      gradient: const LinearGradient(
        colors: <Color>[Color(0xFFFCE7F3), Color(0xFFFFF1F2)],
      ),
      glow: Colors.black.withValues(alpha: 0.05),
      onTap: onTap,
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 19.w),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              const HomeGradientIcon(
                icon: Icons.track_changes_rounded,
                colors: <Color>[Color(0xFFEC4899), Color(0xFFE11D48)],
                size: 46,
              ),
              SizedBox(width: 13.w),
              Expanded(
                child: Text(
                  'hr_daily_challenges'.tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    height: 1.33,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF831843),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(100.w),
                  border: Border.all(color: const Color(0xFFFCE7F3)),
                ),
                child: Text(
                  challenges.valueLabel,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.35,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF9D174D),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 33.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.w),
            child: LinearProgressIndicator(
              value: challenges.progress,
              minHeight: 8.w,
              color: const Color(0xFFDB2777),
              backgroundColor: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeHelpCard extends StatelessWidget {
  const HomeHelpCard({
    required this.title,
    required this.onWhatsApp,
    required this.onWatchVideos,
    super.key,
  });

  final String title;
  final VoidCallback onWhatsApp;
  final VoidCallback onWatchVideos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 13.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFEBFCF3),
            Color(0xFFDCF7CD),
            Color(0xFFDCF7CD),
            Color(0xFFF0F9FA),
          ],
          stops: <double>[0, 0.3, 0.75, 1],
        ),
        borderRadius: BorderRadius.circular(20.w),
        border: Border.all(color: const Color(0xFFB7E89E)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFB7E89E)),
                ),
                child: Icon(
                  Icons.support_agent_rounded,
                  size: 21.w,
                  color: RedesignColors.darkGreen,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    letterSpacing: -0.2,
                    fontWeight: FontWeight.w700,
                    color: RedesignColors.text,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 15.w),
          Row(
            children: <Widget>[
              Expanded(
                child: _HelpButton(
                  label: 'hr_watch_videos'.tr,
                  icon: Icons.play_circle_rounded,
                  color: RedesignColors.darkGreen,
                  edgeColor: RedesignColors.darkGreen,
                  foreground: Colors.white,
                  onTap: onWatchVideos,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _HelpButton(
                  label: 'hr_whatsapp'.tr,
                  icon: Icons.chat_sharp,
                  color: RedesignColors.lime,
                  edgeColor: const Color(0xFF76C449),
                  foreground: const Color(0xFF0E2600),
                  onTap: onWhatsApp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.edgeColor,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color edgeColor;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 24,
      borderWidth: 0,
      borderColor: color,
      edgeColor: edgeColor,
      edgeHeight: 3,
      color: color,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 44.w),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18.w, color: foreground),
              SizedBox(width: 5.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
