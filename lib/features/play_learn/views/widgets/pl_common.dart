import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../play_learn_style.dart';

/// Small press-down effect shared by every tappable chunky surface.
class PlPressable extends StatefulWidget {
  const PlPressable({
    super.key,
    required this.child,
    this.onTap,
    this.depth = 3,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double depth;

  @override
  State<PlPressable> createState() => _PlPressableState();
}

class _PlPressableState extends State<PlPressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: widget.onTap,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 80),
        offset: Offset(0, _down ? widget.depth / 100 : 0),
        child: widget.child,
      ),
    );
  }
}

enum PlButtonStyle { primary, lime, danger, outline }

class PlButton extends StatelessWidget {
  const PlButton({
    super.key,
    required this.label,
    this.onTap,
    this.style = PlButtonStyle.primary,
    this.icon = Icons.arrow_forward_rounded,
    this.leadingIcon,
    this.trailing,
    this.height = 50,
    this.uppercase = false,
  });

  final String label;
  final VoidCallback? onTap;
  final PlButtonStyle style;
  final IconData? icon;
  final IconData? leadingIcon;
  final Widget? trailing;
  final double height;
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final bool disabled = onTap == null;
    final (
      Color fill,
      Color shadow,
      Color text,
      Color border,
    ) = switch (style) {
      PlButtonStyle.primary => (
        PlColors.darkGreen,
        PlColors.darkGreenShadow,
        PlColors.limeSoft,
        PlColors.darkGreenShadow,
      ),
      PlButtonStyle.lime => (
        PlColors.lime,
        PlColors.limeShadow,
        PlColors.deepText,
        PlColors.limeShadow,
      ),
      PlButtonStyle.danger => (
        PlColors.red,
        PlColors.redShadow,
        Colors.white,
        PlColors.redShadow,
      ),
      PlButtonStyle.outline => (
        Colors.white,
        PlColors.borderShadow,
        PlColors.text,
        PlColors.border,
      ),
    };

    return PlPressable(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: disabled ? 0.5 : 1,
        child: Container(
          height: height.h,
          decoration: plChunky(
            fill: fill,
            border: border,
            shadow: shadow,
            radius: 40,
            depth: 4,
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (leadingIcon != null) ...<Widget>[
                Icon(leadingIcon, size: 16.sp, color: text),
                SizedBox(width: 6.w),
              ],
              Flexible(
                child: Text(
                  uppercase ? label.toUpperCase() : label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PlText.body(
                    color: text,
                    size: uppercase ? 12 : 14,
                    weight: FontWeight.w800,
                  ).copyWith(letterSpacing: uppercase ? 0.4 : 0),
                ),
              ),
              if (icon != null && leadingIcon == null) ...<Widget>[
                SizedBox(width: 6.w),
                Icon(icon, size: 16.sp, color: text),
              ],
              if (trailing != null) ...<Widget>[
                SizedBox(width: 10.w),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark green rounded tag, e.g. "LISTENING · AL BAR".
class PlTag extends StatelessWidget {
  const PlTag(this.text, {super.key, this.icon, this.light = false});

  final String text;
  final IconData? icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final Color fill = light ? PlColors.lime : PlColors.darkGreen;
    final Color fg = light ? PlColors.deepText : PlColors.lime;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 11.sp, color: fg),
            SizedBox(width: 4.w),
          ],
          Text(text, style: PlText.label(color: fg, size: 9)),
        ],
      ),
    );
  }
}

/// Outlined small pill, e.g. "1 / 4 PAIRED", "A2".
class PlPill extends StatelessWidget {
  const PlPill(
    this.text, {
    super.key,
    this.icon,
    this.fill = Colors.white,
    this.border = PlColors.border,
    this.color = PlColors.text,
  });

  final String text;
  final IconData? icon;
  final Color fill;
  final Color border;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 11.sp, color: color),
            SizedBox(width: 3.w),
          ],
          Text(text, style: PlText.label(color: color, size: 9)),
        ],
      ),
    );
  }
}

class PlXpPill extends StatelessWidget {
  const PlXpPill(this.xp, {super.key, this.muted = false});

  final int xp;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: plChunky(
        fill: muted ? Colors.white : PlColors.lime,
        border: muted ? PlColors.border : PlColors.limeShadow,
        shadow: muted ? PlColors.borderShadow : PlColors.limeShadow,
        radius: 20,
        depth: 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.bolt_rounded, size: 12.sp, color: PlColors.deepText),
          SizedBox(width: 2.w),
          Text(
            '+$xp XP',
            style: PlText.label(color: PlColors.deepText, size: 9),
          ),
        ],
      ),
    );
  }
}

class PlCircleButton extends StatelessWidget {
  const PlCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 34,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: onTap,
      child: Container(
        width: size.w,
        height: size.w,
        decoration: plChunky(radius: size, depth: 2.5),
        child: Icon(icon, size: (size * 0.5).sp, color: PlColors.text),
      ),
    );
  }
}

class PlProgressBar extends StatelessWidget {
  const PlProgressBar({super.key, required this.value, this.height = 10});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        height: height.h,
        color: PlColors.track,
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: PlColors.lime,
              borderRadius: BorderRadius.circular(20.r),
            ),
          ),
        ),
      ),
    );
  }
}

class PlSessionTopBar extends StatelessWidget {
  const PlSessionTopBar({
    super.key,
    required this.progress,
    required this.xp,
    required this.onClose,
    this.back = false,
  });

  final double progress;
  final int xp;
  final VoidCallback onClose;
  final bool back;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        PlCircleButton(
          icon: back ? Icons.arrow_back_rounded : Icons.close_rounded,
          onTap: onClose,
        ),
        SizedBox(width: 10.w),
        Expanded(child: PlProgressBar(value: progress)),
        SizedBox(width: 10.w),
        PlXpPill(xp),
      ],
    );
  }
}

/// Small letter / number badge used on option tiles.
class PlBadge extends StatelessWidget {
  const PlBadge(this.text, {super.key, required this.tone});

  final String text;
  final PlTone tone;

  @override
  Widget build(BuildContext context) {
    final bool strong = tone == PlTone.selected || tone == PlTone.correct;
    final bool bad = tone == PlTone.incorrect;
    return Container(
      width: 24.w,
      height: 24.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: strong
            ? PlColors.darkGreen
            : bad
            ? PlColors.red
            : PlColors.chip,
      ),
      child: Text(
        text,
        style: PlText.label(
          color: strong
              ? PlColors.lime
              : bad
              ? Colors.white
              : PlColors.mutedText,
          size: 10,
        ),
      ),
    );
  }
}

class PlStatusIcon extends StatelessWidget {
  const PlStatusIcon({super.key, required this.correct, this.size = 18});

  final bool correct;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: correct ? PlColors.darkGreen : PlColors.red,
      ),
      child: Icon(
        correct ? Icons.check_rounded : Icons.close_rounded,
        size: (size * 0.7).sp,
        color: Colors.white,
      ),
    );
  }
}

/// Generic answer tile (A/B/C options, comprehension answers…).
class PlOptionTile extends StatelessWidget {
  const PlOptionTile({
    super.key,
    required this.text,
    required this.tone,
    this.badge,
    this.onTap,
    this.subtitle,
    this.radius = 30,
    this.trailing,
  });

  final String text;
  final String? subtitle;
  final String? badge;
  final PlTone tone;
  final VoidCallback? onTap;
  final double radius;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bool showCheck = tone == PlTone.selected || tone == PlTone.correct;
    return PlPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: BoxConstraints(minHeight: 50.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: tone.decoration(radius: radius),
        child: Row(
          children: <Widget>[
            if (badge != null) ...<Widget>[
              PlBadge(badge!, tone: tone),
              SizedBox(width: 10.w),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    text,
                    style: PlText.body(
                      color: tone.text,
                      size: 13,
                      weight: showCheck || tone == PlTone.incorrect
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: PlText.caption(size: 10)),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (showCheck)
              const PlStatusIcon(correct: true)
            else if (tone == PlTone.incorrect)
              const PlStatusIcon(correct: false),
          ],
        ),
      ),
    );
  }
}

/// Word / phrase chip used in word banks and quick inserts.
class PlChip extends StatelessWidget {
  const PlChip(
    this.text, {
    super.key,
    this.tone = PlTone.neutral,
    this.onTap,
    this.leading,
    this.dense = false,
    this.subtitle,
  });

  final String text;
  final String? subtitle;
  final PlTone tone;
  final VoidCallback? onTap;
  final IconData? leading;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: onTap,
      depth: 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 10.w : 14.w,
          vertical: dense ? 6.h : 9.h,
        ),
        decoration: tone.decoration(radius: 30, depth: 2.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  Icon(leading, size: 13.sp, color: tone.text),
                  SizedBox(width: 4.w),
                ],
                Flexible(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: PlText.body(
                      color: tone.text,
                      size: dense ? 11 : 12,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null)
              Text(subtitle!, style: PlText.caption(size: 9)),
          ],
        ),
      ),
    );
  }
}

/// Screen title + subtitle block used at the top of every challenge.
class PlHeading extends StatelessWidget {
  const PlHeading(this.title, {super.key, this.subtitle, this.size = 20});

  final String title;
  final String? subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: PlText.title(size: size)),
        if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
          SizedBox(height: 4.h),
          Text(subtitle!, style: PlText.caption()),
        ],
      ],
    );
  }
}

class PlSectionLabel extends StatelessWidget {
  const PlSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(text, style: PlText.label(color: PlColors.text, size: 9)),
        ),
        ?trailing,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Audio
// ---------------------------------------------------------------------------

class PlWaveform extends StatelessWidget {
  const PlWaveform({
    super.key,
    required this.progress,
    this.bars = 18,
    this.height = 26,
    this.active = PlColors.lime,
    this.inactive = const Color(0x667FC35A),
  });

  final double progress;
  final int bars;
  final double height;
  final Color active;
  final Color inactive;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height.h,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(bars, (int i) {
          final double h = 0.3 + 0.7 * ((math.sin(i * 1.7) + 1) / 2);
          final bool on = i / bars <= progress;
          return Container(
            width: 3.w,
            height: height.h * h,
            margin: EdgeInsets.symmetric(horizontal: 1.2.w),
            decoration: BoxDecoration(
              color: on ? active : inactive,
              borderRadius: BorderRadius.circular(3.r),
            ),
          );
        }),
      ),
    );
  }
}

/// Simulated audio playback: ticks a progress value while "playing".
mixin PlFakePlayback<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  double playback = 0.3;
  bool playing = false;

  void togglePlayback() {
    if (playing) {
      _timer?.cancel();
      setState(() => playing = false);
      return;
    }
    setState(() {
      playing = true;
      if (playback >= 1) playback = 0;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 120), (Timer t) {
      if (!mounted) return;
      setState(() {
        playback += 0.04;
        if (playback >= 1) {
          playback = 1;
          playing = false;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class PlAudioCard extends StatefulWidget {
  const PlAudioCard({
    super.key,
    required this.tag,
    required this.duration,
    this.showTranscript = true,
    this.speedToggle = false,
    this.hint = 'Tap to listen',
  });

  final String tag;
  final String duration;
  final bool showTranscript;
  final bool speedToggle;
  final String hint;

  @override
  State<PlAudioCard> createState() => _PlAudioCardState();
}

class _PlAudioCardState extends State<PlAudioCard>
    with PlFakePlayback<PlAudioCard> {
  bool _slow = true;

  String get _elapsed {
    final List<String> parts = widget.duration.split(':');
    final int total = int.parse(parts[0]) * 60 + int.parse(parts[1]);
    final int s = (total * playback).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: plChunky(
        fill: PlColors.darkGreen,
        border: PlColors.darkGreenShadow,
        shadow: PlColors.darkGreenShadow,
        radius: 26,
        depth: 4,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.tag,
                  style: PlText.label(color: PlColors.lime, size: 9),
                ),
              ),
              if (!widget.speedToggle)
                PlPill(
                  _slow ? '1.0×' : '0.75×',
                  fill: Colors.transparent,
                  border: const Color(0x66C6F5A4),
                  color: Colors.white,
                ),
              if (widget.showTranscript) ...<Widget>[
                SizedBox(width: 6.w),
                const PlPill(
                  'Transcript',
                  fill: Colors.transparent,
                  border: Color(0x66C6F5A4),
                  color: Colors.white,
                ),
              ],
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: <Widget>[
              PlPressable(
                onTap: togglePlayback,
                child: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: plChunky(
                    fill: PlColors.lime,
                    border: PlColors.limeShadow,
                    shadow: PlColors.darkGreenShadow,
                    radius: 14,
                  ),
                  child: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: PlColors.deepText,
                    size: 26.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    PlWaveform(progress: playback),
                    SizedBox(height: 4.h),
                    Row(
                      children: <Widget>[
                        Text(
                          '$_elapsed / ${widget.duration}',
                          style: PlText.label(
                            color: PlColors.limeSoft,
                            size: 9,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          widget.speedToggle
                              ? (_slow ? '0.5× · Slow pace' : '1.0× · Normal')
                              : widget.hint,
                          style: PlText.label(
                            color: PlColors.limeSoft,
                            size: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.speedToggle) ...<Widget>[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: PlColors.darkGreenShadow,
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Row(
                children: <Widget>[
                  _speedOption(
                    '0.5× · Slow',
                    Icons.slow_motion_video_rounded,
                    _slow,
                    true,
                  ),
                  SizedBox(width: 4.w),
                  _speedOption(
                    '1.0× · Normal',
                    Icons.speed_rounded,
                    !_slow,
                    false,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _speedOption(String label, IconData icon, bool selected, bool slow) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _slow = slow),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 32.h,
          decoration: BoxDecoration(
            color: selected ? PlColors.lime : Colors.transparent,
            borderRadius: BorderRadius.circular(30.r),
            border: Border.all(
              color: selected ? PlColors.lime : const Color(0x66C6F5A4),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 13.sp,
                color: selected ? PlColors.deepText : Colors.white,
              ),
              SizedBox(width: 4.w),
              Text(
                label,
                style: PlText.label(
                  color: selected ? PlColors.deepText : Colors.white,
                  size: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feedback sheet
// ---------------------------------------------------------------------------

class PlFeedbackSheet extends StatelessWidget {
  const PlFeedbackSheet({
    super.key,
    required this.correct,
    required this.title,
    required this.detail,
    required this.xp,
    required this.onContinue,
  });

  final bool correct;
  final String title;
  final String detail;
  final int xp;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final Color fill = correct ? PlColors.paleGreen : PlColors.redSoft;
    final Color fg = correct ? PlColors.deepText : PlColors.red;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16.w,
        18.h,
        16.w,
        16.h + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: correct ? PlColors.lime : PlColors.red,
                  border: Border.all(
                    color: correct ? PlColors.darkGreen : PlColors.redShadow,
                    width: 1.6,
                  ),
                ),
                child: Icon(
                  correct ? Icons.check_rounded : Icons.close_rounded,
                  size: 18.sp,
                  color: correct ? PlColors.darkGreen : Colors.white,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: PlText.title(color: fg, size: 16)),
                    SizedBox(height: 2.h),
                    Text(detail, style: PlText.caption(color: fg, size: 11)),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (correct)
                PlXpPill(xp)
              else
                const PlPill(
                  'REVIEW',
                  fill: Colors.white,
                  border: PlColors.redBorder,
                  color: PlColors.red,
                ),
            ],
          ),
          SizedBox(height: 14.h),
          PlButton(
            label: 'Continue',
            style: correct ? PlButtonStyle.primary : PlButtonStyle.danger,
            onTap: onContinue,
          ),
        ],
      ),
    );
  }
}

/// Chunky white card container used for passages, prompts etc.
class PlCard extends StatelessWidget {
  const PlCard({
    super.key,
    required this.child,
    this.fill = Colors.white,
    this.border = PlColors.border,
    this.shadow = PlColors.borderShadow,
    this.radius = 22,
    this.padding,
  });

  final Widget child;
  final Color fill;
  final Color border;
  final Color shadow;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(14.w),
      decoration: plChunky(
        fill: fill,
        border: border,
        shadow: shadow,
        radius: radius,
        depth: 4,
      ),
      child: child,
    );
  }
}
