import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

/// Colors and parts shared by the redesigned career track pages.
abstract final class JobRedesignColors {
  static const Color background = Color(0xFFFAFDF8);
  static const Color darkGreen = Color(0xFF1C482B);
  static const Color lime = Color(0xFFA5E87C);
  static const Color green = Color(0xFF2F6B12);
  static const Color text = Color(0xFF1D2A21);
  static const Color mutedText = Color(0xFF5F6B62);
  static const Color softGreen = Color(0xFFE9F3E4);
  static const Color border = Color(0xFFD3E2CE);
}

TextStyle jobRedesignText(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color color = JobRedesignColors.text,
  double height = 1.3,
}) {
  return TextStyle(
    fontSize: size.sp,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

/// Page frame: a square back button with the title beside it, then the body.
class JobRedesignPage extends StatelessWidget {
  const JobRedesignPage({
    required this.title,
    required this.children,
    this.onRefresh,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        18.w,
        12.w,
        18.w,
        32.w + MediaQuery.paddingOf(context).bottom,
      ),
      children: <Widget>[
        Row(
          children: <Widget>[
            Material(
              color: JobRedesignColors.softGreen,
              borderRadius: BorderRadius.circular(12.w),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: Get.back<void>,
                child: SizedBox.square(
                  dimension: 44.w,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 24.w,
                    color: JobRedesignColors.green,
                    semanticLabel: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: jobRedesignText(18, weight: FontWeight.w800),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.w),
        ...children,
      ],
    );

    return Scaffold(
      backgroundColor: JobRedesignColors.background,
      body: SafeArea(
        bottom: false,
        child: onRefresh == null
            ? list
            : RefreshIndicator(
                color: JobRedesignColors.green,
                onRefresh: onRefresh!,
                child: list,
              ),
      ),
    );
  }
}

/// Rounded surface with a thin border and an optional tap action.
class JobRedesignCard extends StatelessWidget {
  const JobRedesignCard({
    required this.child,
    this.color = Colors.white,
    this.borderColor = JobRedesignColors.border,
    this.radius = 14,
    this.padding,
    this.onTap,
    super.key,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.w),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding ?? EdgeInsets.all(12.w), child: child),
      ),
    );
  }
}
