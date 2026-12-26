import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'redesign_surface.dart';

/// Full-width button with a round arrow, used on the large redesigned cards.
class RedesignArrowButton extends StatelessWidget {
  const RedesignArrowButton({
    required this.label,
    required this.colors,
    required this.edgeColor,
    required this.onTap,
    this.height = 64,
    super.key,
  });

  final String label;
  final List<Color> colors;
  final Color edgeColor;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: height / 2,
      borderColor: colors.first,
      borderWidth: 0,
      edgeColor: edgeColor,
      gradient: LinearGradient(colors: colors),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height.w),
        child: Padding(
          padding: EdgeInsets.fromLTRB(26.w, 8.w, 24.w, 8.w),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 20.w,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
