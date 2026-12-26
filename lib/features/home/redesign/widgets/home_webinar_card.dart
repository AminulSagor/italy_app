import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/redesign_arrow_button.dart';
import '../../../../core/widgets/redesign_surface.dart';
import '../../../webinar/models/webinar_models.dart';
import '../../models/home_models.dart';
import 'home_skill_tiles.dart';

/// Shows the live or next webinar and opens the webinar page.
class HomeWebinarCard extends StatelessWidget {
  const HomeWebinarCard({
    required this.webinar,
    required this.onTap,
    super.key,
  });

  final WebinarItemModel webinar;
  final VoidCallback onTap;

  static const Color _titleColor = Color(0xFF1E1B4B);
  static const Color _accentColor = Color(0xFF4338CA);

  @override
  Widget build(BuildContext context) {
    final bool isLive = webinar.status.toLowerCase() == 'live';
    final DateTime? date = webinar.dateTime;
    final String host = webinar.hostTeacherName.trim();

    return RedesignSurface(
      radius: 32,
      edgeColor: const Color(0xFFC7D2FE),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFFE0E7FF), Color(0xFFF5F3FF)],
      ),
      glow: Colors.black.withValues(alpha: 0.05),
      onTap: onTap,
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const HomeGradientIcon(
                icon: Icons.videocam_rounded,
                colors: <Color>[Color(0xFF6366F1), Color(0xFF4338CA)],
                size: 46,
              ),
              SizedBox(width: 13.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _StatusPill(isLive: isLive),
                    SizedBox(height: 5.w),
                    Text(
                      webinar.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 1.33,
                        letterSpacing: -0.1,
                        fontWeight: FontWeight.w700,
                        color: _titleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.w),
          if (host.isNotEmpty) _Detail(icon: Icons.person_rounded, text: host),
          if (!isLive && date != null) ...<Widget>[
            SizedBox(height: 6.w),
            _Detail(
              icon: Icons.schedule_rounded,
              text: formatHomeDateTime(date),
            ),
          ],
          SizedBox(height: 14.w),
          RedesignArrowButton(
            label: isLive && webinar.isEligible
                ? 'join_now'.tr
                : 'view_all_sessions'.tr,
            colors: const <Color>[Color(0xFF4F46E5), _accentColor],
            edgeColor: const Color(0xFF312E81),
            height: 48,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isLive});

  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final Color color = isLive
        ? const Color(0xFFBE123C)
        : HomeWebinarCard._accentColor;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(100.w),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        isLive ? 'live_now'.tr : 'upcoming_webinar'.tr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.sp,
          height: 1.35,
          letterSpacing: 0.2,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17.w, color: HomeWebinarCard._accentColor),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF3F3D63),
            ),
          ),
        ),
      ],
    );
  }
}
