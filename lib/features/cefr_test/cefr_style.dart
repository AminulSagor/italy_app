import 'package:flutter/material.dart';

import '../play_learn/play_learn_style.dart';

export '../play_learn/play_learn_style.dart';

/// Extra tokens used by the CEFR Level Test screens. The base palette, text
/// styles and the chunky card look are shared with Play & Learn.
class CefrColors {
  CefrColors._();

  static const Color yellow = Color(0xFFF7C948);
  static const Color yellowShadow = Color(0xFFD9A514);
  static const Color yellowSoft = Color(0xFFFFF4CC);
  static const Color yellowText = Color(0xFF8A6200);

  static const Color blue = Color(0xFF2F6FB0);
  static const Color blueSoft = Color(0xFFE3F0FB);
  static const Color blueBorder = Color(0xFFB8D5F0);
  static const Color blueBar = Color(0xFF4DA3E8);

  static const Color purple = Color(0xFF7A4FB5);
  static const Color purpleSoft = Color(0xFFF0E8FB);
  static const Color purpleBorder = Color(0xFFD6C4F0);

  static const Color greenBar = Color(0xFF7ACB47);
  static const Color heroTop = Color(0xFF3D7C17);
  static const Color heroBottom = Color(0xFF24550A);
  static const Color paleCard = Color(0xFFF5FBF0);
}

/// Small coloured chip tones (category chips, level badges, icon boxes).
enum CefrTone { green, blue, purple, yellow, red, peach }

extension CefrToneStyle on CefrTone {
  Color get fill => switch (this) {
    CefrTone.green => PlColors.paleGreen,
    CefrTone.blue => CefrColors.blueSoft,
    CefrTone.purple => CefrColors.purpleSoft,
    CefrTone.yellow => CefrColors.yellowSoft,
    CefrTone.red => PlColors.redSoft,
    CefrTone.peach => PlColors.peach,
  };

  Color get border => switch (this) {
    CefrTone.green => PlColors.paleGreenBorder,
    CefrTone.blue => CefrColors.blueBorder,
    CefrTone.purple => CefrColors.purpleBorder,
    CefrTone.yellow => CefrColors.yellow,
    CefrTone.red => PlColors.redBorder,
    CefrTone.peach => PlColors.peachBorder,
  };

  Color get text => switch (this) {
    CefrTone.green => PlColors.darkGreen,
    CefrTone.blue => CefrColors.blue,
    CefrTone.purple => CefrColors.purple,
    CefrTone.yellow => CefrColors.yellowText,
    CefrTone.red => PlColors.red,
    CefrTone.peach => PlColors.brown,
  };
}
