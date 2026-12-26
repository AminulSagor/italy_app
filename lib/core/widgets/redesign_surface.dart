import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Colors shared by the redesigned Home, navigation and course screens.
abstract final class RedesignColors {
  static const Color background = Color(0xFFF9F9F9);
  static const Color text = Color(0xFF1A1C1C);
  static const Color mutedText = Color(0xFF42493C);
  static const Color darkGreen = Color(0xFF1E4F00);
  static const Color green = Color(0xFF2A6900);
  static const Color lime = Color(0xFF84FB42);
  static const Color softLime = Color(0xFFADF683);
  static const Color edge = Color(0xFFC1C9B6);
}

/// Tappable card with the solid lower edge used across the redesign.
class RedesignSurface extends StatelessWidget {
  const RedesignSurface({
    required this.child,
    required this.radius,
    required this.edgeColor,
    this.color,
    this.gradient,
    this.background,
    this.borderColor = Colors.white,
    this.borderWidth = 3,
    this.edgeHeight = 4,
    this.glow,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final double radius;
  final Color edgeColor;
  final Color? color;
  final Gradient? gradient;

  /// Fills the card behind [child], above [color] and [gradient].
  final Widget? background;
  final Color borderColor;
  final double borderWidth;
  final double edgeHeight;
  final Color? glow;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = BorderRadius.circular(radius.w);

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: Padding(
        padding: EdgeInsets.only(bottom: edgeHeight.w),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            boxShadow: <BoxShadow>[
              if (glow != null)
                BoxShadow(
                  color: glow!,
                  blurRadius: 16.w,
                  offset: Offset(0, 8.w),
                ),
              BoxShadow(color: edgeColor, offset: Offset(0, edgeHeight.w)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                color: color,
                gradient: gradient,
                borderRadius: borderRadius,
                border: Border.all(color: borderColor, width: borderWidth.w),
              ),
              child: background == null
                  ? _buildTapArea()
                  : Stack(
                      fit: StackFit.passthrough,
                      children: <Widget>[
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              (radius - borderWidth).w,
                            ),
                            child: background,
                          ),
                        ),
                        // Ink is drawn on the nearest Material, so the tap
                        // effect needs one above the background.
                        Material(
                          type: MaterialType.transparency,
                          child: _buildTapArea(),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTapArea() {
    return InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    );
  }
}
