import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Visual tokens for the Play & Learn feature (taken from the Figma
/// "Play & Learn" section). Everything is kept local to the feature so the
/// design can evolve without touching the global theme.
class PlColors {
  PlColors._();

  static const Color background = Color(0xFFF7F7F5);
  static const Color surface = Colors.white;

  static const Color darkGreen = Color(0xFF2F6A0E);
  static const Color darkGreenShadow = Color(0xFF1F4A06);
  static const Color deepText = Color(0xFF1F2A12);
  static const Color lime = Color(0xFF9DF06A);
  static const Color limeShadow = Color(0xFF5FAE34);
  static const Color limeSoft = Color(0xFFC6F5A4);
  static const Color paleGreen = Color(0xFFE2F8D3);
  static const Color paleGreenBorder = Color(0xFF9ED67A);

  static const Color text = Color(0xFF1F2328);
  static const Color mutedText = Color(0xFF6B7075);
  static const Color faintText = Color(0xFFA2A7AB);

  static const Color border = Color(0xFFDADDD4);
  static const Color borderShadow = Color(0xFFC8CCC0);
  static const Color track = Color(0xFFE4E6E1);
  static const Color chip = Color(0xFFF1F2EF);

  static const Color red = Color(0xFFB3261E);
  static const Color redShadow = Color(0xFF7E140E);
  static const Color redSoft = Color(0xFFFBE0DC);
  static const Color redBorder = Color(0xFFE9A59D);

  static const Color peach = Color(0xFFFCEBDD);
  static const Color peachBorder = Color(0xFFF1C49F);
  static const Color brown = Color(0xFF7A4A1E);
  static const Color orange = Color(0xFFE48A3A);
}

class PlText {
  PlText._();

  static TextStyle title({Color color = PlColors.text, double size = 20}) =>
      TextStyle(
        fontSize: size.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        height: 1.2,
        color: color,
      );

  static TextStyle body({
    Color color = PlColors.text,
    double size = 13,
    FontWeight weight = FontWeight.w500,
    double height = 1.35,
  }) => TextStyle(
    fontSize: size.sp,
    fontWeight: weight,
    height: height,
    color: color,
  );

  static TextStyle caption({
    Color color = PlColors.mutedText,
    double size = 11,
  }) => TextStyle(
    fontSize: size.sp,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: color,
  );

  static TextStyle label({Color color = PlColors.text, double size = 10}) =>
      TextStyle(
        fontSize: size.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.4,
        height: 1.2,
        color: color,
      );
}

/// The "chunky" 3D card look used across the design: a solid border plus a
/// hard, unblurred shadow offset downward.
BoxDecoration plChunky({
  Color fill = PlColors.surface,
  Color border = PlColors.border,
  Color shadow = PlColors.borderShadow,
  double radius = 18,
  double depth = 3,
  double borderWidth = 1.4,
  bool dashed = false,
}) {
  return BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(radius.r),
    border: Border.all(color: border, width: borderWidth),
    boxShadow: depth <= 0
        ? null
        : <BoxShadow>[
            BoxShadow(color: shadow, offset: Offset(0, depth.h), blurRadius: 0),
          ],
  );
}

enum PlTone { neutral, selected, correct, incorrect, muted }

extension PlToneStyle on PlTone {
  Color get fill => switch (this) {
    PlTone.neutral => PlColors.surface,
    PlTone.selected => PlColors.limeSoft,
    PlTone.correct => PlColors.limeSoft,
    PlTone.incorrect => PlColors.redSoft,
    PlTone.muted => PlColors.chip,
  };

  Color get border => switch (this) {
    PlTone.neutral => PlColors.border,
    PlTone.selected => PlColors.darkGreen,
    PlTone.correct => PlColors.darkGreen,
    PlTone.incorrect => PlColors.red,
    PlTone.muted => PlColors.border,
  };

  Color get shadow => switch (this) {
    PlTone.neutral => PlColors.borderShadow,
    PlTone.selected => PlColors.darkGreen,
    PlTone.correct => PlColors.darkGreen,
    PlTone.incorrect => PlColors.red,
    PlTone.muted => PlColors.borderShadow,
  };

  Color get text => switch (this) {
    PlTone.incorrect => PlColors.red,
    PlTone.muted => PlColors.faintText,
    PlTone.selected || PlTone.correct => PlColors.deepText,
    PlTone.neutral => PlColors.text,
  };

  BoxDecoration decoration({double radius = 18, double depth = 3}) => plChunky(
    fill: fill,
    border: border,
    shadow: shadow,
    radius: radius,
    depth: depth,
  );
}
