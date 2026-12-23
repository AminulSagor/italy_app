import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../play_learn/views/widgets/pl_common.dart';
import '../../cefr_style.dart';

export '../../../play_learn/views/widgets/pl_common.dart';

/// Gets the CEFR controller, creating it if the screen was opened directly.
T cefrFind<T extends GetxController>(T Function() create) =>
    Get.isRegistered<T>() ? Get.find<T>() : Get.put<T>(create());

/// Background + safe area used by every CEFR screen.
class CefrScaffold extends StatelessWidget {
  const CefrScaffold({
    super.key,
    required this.top,
    required this.body,
    this.bottom,
    this.scroll = true,
  });

  final Widget top;
  final Widget body;
  final Widget? bottom;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: top,
            ),
            Expanded(
              child: scroll
                  ? SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                      child: body,
                    )
                  : Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                      child: body,
                    ),
            ),
            if (bottom != null)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

/// Top row: circular back/close button, centred title, trailing action.
class CefrTopBar extends StatelessWidget {
  const CefrTopBar({
    super.key,
    required this.title,
    this.leadingIcon = Icons.arrow_back_rounded,
    this.onLeading,
    this.trailing,
    this.showHelp = true,
    this.onHelp,
  });

  final String title;
  final IconData leadingIcon;
  final VoidCallback? onLeading;
  final Widget? trailing;
  final bool showHelp;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final Widget right =
        trailing ??
        (showHelp
            ? PlCircleButton(
                icon: Icons.help_outline_rounded,
                onTap: onHelp ?? () => showCefrHelpSheet(context),
              )
            : SizedBox(width: 34.w));
    return SizedBox(
      height: 44.h,
      child: Row(
        children: <Widget>[
          PlCircleButton(icon: leadingIcon, onTap: onLeading ?? Get.back),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PlText.body(size: 12, weight: FontWeight.w700),
            ),
          ),
          SizedBox(width: 8.w),
          right,
        ],
      ),
    );
  }
}

/// Small rounded coloured chip ("Grammar & syntax", "A2", "~3–4 mins"…).
class CefrToneChip extends StatelessWidget {
  const CefrToneChip(
    this.text, {
    super.key,
    this.tone = CefrTone.green,
    this.icon,
    this.size = 10,
    this.bordered = false,
  });

  final String text;
  final CefrTone tone;
  final IconData? icon;
  final double size;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular(20.r),
        border: bordered ? Border.all(color: tone.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: (size + 1).sp, color: tone.text),
            SizedBox(width: 3.w),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PlText.label(color: tone.text, size: size),
            ),
          ),
        ],
      ),
    );
  }
}

/// Light-green uppercase tag at the top of a question card.
class CefrTypeTag extends StatelessWidget {
  const CefrTypeTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return CefrToneChip(text, size: 8.5, bordered: true);
  }
}

/// Rounded square icon box in a soft tone.
class CefrIconBox extends StatelessWidget {
  const CefrIconBox(this.icon, {super.key, required this.tone, this.size = 34});

  final IconData icon;
  final CefrTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular((size * 0.32).r),
        border: Border.all(color: tone.border),
      ),
      child: Icon(icon, size: (size * 0.5).sp, color: tone.text),
    );
  }
}

/// Dark green gradient hero card.
class CefrHeroCard extends StatelessWidget {
  const CefrHeroCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[CefrColors.heroTop, CefrColors.heroBottom],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: PlColors.darkGreenShadow, width: 1.4),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: PlColors.limeShadow,
            offset: Offset(0, 4.h),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Yellow rounded badge icon (trophy / award) on hero cards.
class CefrYellowBadge extends StatelessWidget {
  const CefrYellowBadge({
    super.key,
    this.icon = Icons.workspace_premium_rounded,
    this.size = 40,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: plChunky(
        fill: CefrColors.yellow,
        border: CefrColors.yellowShadow,
        shadow: CefrColors.yellowShadow,
        radius: size * 0.3,
        depth: 2.5,
      ),
      child: Icon(icon, size: (size * 0.55).sp, color: PlColors.brown),
    );
  }
}

/// Bottom Continue button: grey when disabled, dark green when enabled,
/// with a helper line underneath.
class CefrContinueButton extends StatelessWidget {
  const CefrContinueButton({
    super.key,
    required this.enabled,
    required this.onTap,
    this.label = 'Continue',
    this.icon = Icons.arrow_forward_rounded,
    this.helper,
  });

  final bool enabled;
  final VoidCallback onTap;
  final String label;
  final IconData icon;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (enabled)
          PlButton(label: label, icon: icon, onTap: onTap)
        else
          Container(
            height: 50.h,
            decoration: plChunky(
              fill: const Color(0xFFE9EAE6),
              border: PlColors.border,
              shadow: PlColors.borderShadow,
              radius: 40,
              depth: 3,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  label,
                  style: PlText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: PlColors.mutedText,
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(icon, size: 16.sp, color: PlColors.mutedText),
              ],
            ),
          ),
        if (helper != null) ...<Widget>[
          SizedBox(height: 6.h),
          Text(
            helper!,
            textAlign: TextAlign.center,
            style: PlText.caption(size: 10),
          ),
        ],
      ],
    );
  }
}

/// Selectable rounded tile with a light-green selected state.
class CefrSelectTile extends StatelessWidget {
  const CefrSelectTile({
    super.key,
    required this.selected,
    required this.child,
    this.onTap,
    this.radius = 14,
    this.padding,
    this.minHeight = 44,
    this.dashed = false,
  });

  final bool selected;
  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double minHeight;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: onTap,
      depth: 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: BoxConstraints(minHeight: minHeight.h),
        padding:
            padding ?? EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: plChunky(
          fill: selected ? PlColors.paleGreen : Colors.white,
          border: selected ? PlColors.darkGreen : PlColors.border,
          shadow: selected ? PlColors.limeShadow : PlColors.borderShadow,
          radius: radius,
          depth: 3,
        ),
        child: child,
      ),
    );
  }
}

/// Bold title line + optional caption, used inside cards.
class CefrPrompt extends StatelessWidget {
  const CefrPrompt(this.text, {super.key, this.caption, this.size = 13.5});

  final String text;
  final String? caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          text,
          style: PlText.body(size: size, weight: FontWeight.w800),
        ),
        if (caption != null) ...<Widget>[
          SizedBox(height: 4.h),
          Text(caption!, style: PlText.caption(size: 10.5)),
        ],
      ],
    );
  }
}

/// Dashed-looking placeholder slot (used for blanks & answer areas).
class CefrDashedBox extends StatelessWidget {
  const CefrDashedBox({
    super.key,
    required this.child,
    this.active = false,
    this.filled = false,
    this.radius = 12,
    this.padding,
    this.onTap,
    this.minHeight,
  });

  final Widget child;
  final bool active;
  final bool filled;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double? minHeight;

  @override
  Widget build(BuildContext context) {
    final Color border = active || filled
        ? PlColors.darkGreen
        : PlColors.faintText;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: border,
          radius: radius.r,
          dashed: !filled,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: BoxConstraints(minHeight: minHeight ?? 0),
          padding: padding ?? EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: filled || active
                ? PlColors.paleGreen.withValues(alpha: 0.7)
                : PlColors.chip.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(radius.r),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.dashed,
  });

  final Color color;
  final double radius;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final Path path = Path()..addRRect(rrect);
    if (!dashed) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.dashed != dashed || old.radius != radius;
}

/// Generic "how it works" bottom sheet behind the (?) buttons.
void showCefrHelpSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (BuildContext context) => Padding(
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 28.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('How the level test works', style: PlText.title(size: 18)),
          SizedBox(height: 8.h),
          Text(
            'Stage 1 is a short AI speaking conversation (5 prompts). Stage 2 '
            'is 30 quick language questions on vocabulary, grammar and '
            'sentence structure. Your answers are combined into an official '
            'CEFR band from A0 to B1.',
            style: PlText.body(size: 13, color: PlColors.mutedText),
          ),
          SizedBox(height: 16.h),
          PlButton(label: 'Got it', icon: null, onTap: Get.back),
        ],
      ),
    ),
  );
}
