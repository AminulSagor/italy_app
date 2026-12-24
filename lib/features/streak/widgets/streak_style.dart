import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/redesign_surface.dart';

abstract final class StreakColors {
  static const Color main = Color(0xFFC2410C);
  static const Color dark = Color(0xFF9A3412);
  static const Color pale = Color(0xFFFFF7ED);
  static const Color paleEdge = Color(0xFFFED7AA);
  static const Color missed = Color(0xFFB91C1C);
  static const Color missedPale = Color(0xFFFEE2E2);
  static const Color grey = Color(0xFFF3F3F3);
  static const Color greyEdge = Color(0xFFD6D8D2);

  static const LinearGradient gradient = LinearGradient(
    colors: <Color>[dark, main],
  );
}

String streakDate(String pattern, DateTime date) {
  final String locale = Get.locale?.languageCode ?? 'en';
  // The bundled month names load synchronously and only once.
  initializeDateFormatting(locale);
  return DateFormat(pattern, locale).format(date);
}

String streakCount(String key, int count) =>
    key.trParams(<String, String>{'count': '$count'});

/// Like [streakCount], with a separate `_one` text for a single day.
String streakDays(String key, int count) =>
    count == 1 ? '${key}_one'.tr : streakCount(key, count);

class StreakSectionTitle extends StatelessWidget {
  const StreakSectionTitle(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17.sp,
                height: 1.4,
                letterSpacing: -0.3,
                fontWeight: FontWeight.w700,
                color: RedesignColors.text,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class StreakRoundButton extends StatelessWidget {
  const StreakRoundButton({
    required this.icon,
    required this.onTap,
    this.size = 36,
    this.color = Colors.white,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      child: Material(
        color: color,
        shape: const CircleBorder(side: BorderSide(color: RedesignColors.edge)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size.w,
            child: Icon(
              icon,
              size: 20.w,
              color: RedesignColors.text.withValues(
                alpha: onTap == null ? 0.3 : 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StreakPill extends StatelessWidget {
  const StreakPill({
    required this.label,
    this.icon,
    this.color = StreakColors.grey,
    this.borderColor,
    this.textColor = RedesignColors.mutedText,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color? borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(100.w),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14.w, color: textColor),
            SizedBox(width: 4.w),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              height: 1.35,
              letterSpacing: 0.2,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wide orange button used for the freeze actions.
class StreakPrimaryButton extends StatelessWidget {
  const StreakPrimaryButton({
    required this.label,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 24,
      borderWidth: 0,
      borderColor: Colors.transparent,
      edgeColor: StreakColors.dark,
      edgeHeight: 3,
      gradient: StreakColors.gradient,
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.ac_unit_rounded, size: 18.w, color: Colors.white),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[SizedBox(width: 8.w), trailing!],
        ],
      ),
    );
  }
}
