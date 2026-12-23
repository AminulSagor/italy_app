import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/play_learn_models.dart';
import '../../play_learn_style.dart';
import '../widgets/pl_common.dart';
import 'pl_challenge_base.dart';

enum _MicState { idle, recording, validated, skipped }

/// One body for every speaking challenge. Recording is simulated: tapping the
/// mic "listens" for a moment and then shows the dummy transcript as a
/// validated response. "Can't speak right now?" records a miss so the
/// incorrect feedback state can be reviewed as well.
class PlOralBody extends PlChallengeBody<PlOralChallenge> {
  const PlOralBody({
    super.key,
    required super.challenge,
    required super.locked,
    required super.onAnswer,
  });

  @override
  State<PlOralBody> createState() => _PlOralBodyState();
}

class _PlOralBodyState extends State<PlOralBody>
    with SingleTickerProviderStateMixin {
  _MicState _mic = _MicState.idle;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _timer;
  bool _showExample = true;
  int _cueIndex = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _record() {
    if (widget.locked || _mic == _MicState.recording) return;
    setState(() => _mic = _MicState.recording);
    _pulse.repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      _pulse.stop();
      setState(() => _mic = _MicState.validated);
      widget.onAnswer(complete: true, correct: true);
    });
  }

  void _skip() {
    if (widget.locked) return;
    _timer?.cancel();
    _pulse.stop();
    setState(() => _mic = _MicState.skipped);
    widget.onAnswer(complete: true, correct: false);
  }

  @override
  Widget build(BuildContext context) {
    final PlOralChallenge c = widget.challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (c.layout != PlOralLayout.prompt) ...<Widget>[
          Row(
            children: <Widget>[
              PlTag(c.tag, icon: _tagIcon(c.layout)),
              const Spacer(),
              if (c.layout == PlOralLayout.shadow)
                const PlPill('0.8× Gentle', icon: Icons.speed_rounded),
            ],
          ),
          SizedBox(height: 12.h),
        ],
        ..._prompt(c),
        SizedBox(height: 14.h),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: switch (_mic) {
            _MicState.validated => _resultCard(c, true),
            _MicState.skipped => _resultCard(c, false),
            _ => _micCard(c),
          },
        ),
      ],
    );
  }

  IconData _tagIcon(PlOralLayout l) => switch (l) {
    PlOralLayout.roleplay => Icons.forum_rounded,
    PlOralLayout.targetWords => Icons.extension_rounded,
    PlOralLayout.question => Icons.help_rounded,
    PlOralLayout.picture => Icons.photo_camera_rounded,
    PlOralLayout.shadow => Icons.record_voice_over_rounded,
    PlOralLayout.prompt => Icons.mic_rounded,
  };

  // -- prompts --------------------------------------------------------------

  List<Widget> _prompt(PlOralChallenge c) {
    switch (c.layout) {
      case PlOralLayout.prompt:
        return <Widget>[_greenPromptCard(c)];
      case PlOralLayout.roleplay:
      case PlOralLayout.shadow:
        return <Widget>[_speakerCard(c)];
      case PlOralLayout.targetWords:
        return <Widget>[
          PlHeading(c.title, subtitle: c.subtitle, size: 19),
          SizedBox(height: 12.h),
          _targetWords(c),
        ];
      case PlOralLayout.question:
        return <Widget>[
          PlCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  c.speaker ?? '',
                  style: PlText.label(color: PlColors.darkGreen, size: 9),
                ),
                SizedBox(height: 6.h),
                Text(c.title, style: PlText.title(size: 20)),
                SizedBox(height: 4.h),
                Text(c.gloss ?? '', style: PlText.caption(size: 10)),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Align(
            alignment: Alignment.centerRight,
            child: Text('QUICK ANSWER IDEAS', style: PlText.label(size: 9)),
          ),
          SizedBox(height: 8.h),
          for (int i = 0; i < c.items.length; i++)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: PlChip(
                  c.items[i].text,
                  leading: Icons.chat_bubble_outline_rounded,
                  tone: i == _cueIndex ? PlTone.selected : PlTone.neutral,
                  onTap: () => setState(() => _cueIndex = i),
                ),
              ),
            ),
        ];
      case PlOralLayout.picture:
        return <Widget>[
          PlHeading(c.title, subtitle: c.subtitle, size: 19),
          SizedBox(height: 12.h),
          PlCard(
            padding: EdgeInsets.all(10.w),
            child: Column(
              children: <Widget>[
                Container(
                  height: 150.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18.r),
                    gradient: const LinearGradient(
                      colors: <Color>[
                        Color(0xFF5B2E12),
                        Color(0xFFD9822B),
                        Color(0xFFF6C27A),
                      ],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 70.sp,
                        color: const Color(0x66FFE0A3),
                      ),
                      Positioned(
                        right: 30.w,
                        bottom: 18.h,
                        child: Icon(
                          Icons.local_pizza_rounded,
                          size: 52.sp,
                          color: Colors.white,
                        ),
                      ),
                      Positioned(
                        left: 30.w,
                        bottom: 14.h,
                        child: Icon(
                          Icons.person_rounded,
                          size: 64.sp,
                          color: const Color(0xFFFFF3E0),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 6.w,
                  children: <Widget>[
                    for (int i = 0; i < c.items.length; i++)
                      PlChip(
                        c.items[i].text,
                        dense: true,
                        tone: i == _cueIndex ? PlTone.selected : PlTone.muted,
                        onTap: () => setState(() => _cueIndex = i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ];
    }
  }

  Widget _greenPromptCard(PlOralChallenge c) {
    return PlCard(
      fill: PlColors.darkGreen,
      border: PlColors.darkGreenShadow,
      shadow: PlColors.darkGreenShadow,
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              PlTag(c.tag, light: true, icon: Icons.record_voice_over_rounded),
              const Spacer(),
              if (c.cue != null)
                const PlPill('A2', fill: PlColors.lime, border: PlColors.lime),
            ],
          ),
          SizedBox(height: 10.h),
          Text(c.title, style: PlText.title(color: Colors.white, size: 19)),
          SizedBox(height: 10.h),
          if (c.body != null)
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: PlColors.limeSoft,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    c.body!,
                    style: PlText.body(size: 12.5, color: PlColors.deepText),
                  ),
                  if (c.cue != null) ...<Widget>[
                    Divider(height: 14.h, color: PlColors.paleGreenBorder),
                    Row(
                      children: <Widget>[
                        const PlPill(
                          'CUE',
                          fill: PlColors.lime,
                          border: PlColors.lime,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            c.cue!,
                            style: PlText.body(
                              size: 11.5,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          for (int i = 0; i < c.items.length; i++)
            Container(
              margin: EdgeInsets.only(bottom: 6.h),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: PlColors.darkGreenShadow,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      c.items[i].text,
                      style: PlText.body(size: 11.5, color: Colors.white),
                    ),
                  ),
                  Icon(
                    _mic == _MicState.validated || i == 0
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 15.sp,
                    color: PlColors.lime,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _speakerCard(PlOralChallenge c) {
    final bool shadow = c.layout == PlOralLayout.shadow;
    return PlCard(
      fill: PlColors.darkGreen,
      border: PlColors.darkGreenShadow,
      shadow: PlColors.darkGreenShadow,
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (!shadow) ...<Widget>[
                CircleAvatar(
                  radius: 11.r,
                  backgroundColor: PlColors.lime,
                  child: Text(
                    'M',
                    style: PlText.label(color: PlColors.deepText, size: 10),
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  c.speaker ?? '',
                  style: PlText.body(
                    size: 11,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ] else
                Text(
                  'LISTEN & REPEAT TOGETHER',
                  style: PlText.label(color: PlColors.lime, size: 9),
                ),
              const Spacer(),
              if (shadow)
                PlPill(
                  c.step ?? '',
                  fill: Colors.transparent,
                  border: const Color(0x66C6F5A4),
                  color: Colors.white,
                )
              else
                const PlPill(
                  'Listen',
                  icon: Icons.volume_up_rounded,
                  fill: Colors.transparent,
                  border: Color(0x66C6F5A4),
                  color: Colors.white,
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(c.title, style: PlText.title(color: Colors.white, size: 19)),
          if (c.gloss != null) ...<Widget>[
            SizedBox(height: 4.h),
            Text(
              c.gloss!,
              style: PlText.caption(color: PlColors.limeSoft, size: 10),
            ),
          ],
          SizedBox(height: 10.h),
          if (shadow)
            Row(
              children: <Widget>[
                const PlChip(
                  'Play phrase',
                  dense: true,
                  leading: Icons.volume_up_rounded,
                  tone: PlTone.selected,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Container(
                    height: 26.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: PlColors.darkGreenShadow,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    alignment: Alignment.centerLeft,
                    child: const PlWaveform(
                      progress: 0.35,
                      bars: 10,
                      height: 14,
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: PlColors.darkGreenShadow,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      c.cue ?? '',
                      style: PlText.body(size: 11, color: PlColors.limeSoft),
                    ),
                  ),
                  PlPill(
                    c.step ?? '',
                    fill: PlColors.lime,
                    border: PlColors.lime,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _targetWords(PlOralChallenge c) {
    return PlCard(
      fill: PlColors.peach,
      border: PlColors.peachBorder,
      shadow: PlColors.peachBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('TARGET WORDS', style: PlText.label(size: 9)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showExample = !_showExample),
                child: PlPill(
                  _showExample ? 'Hide example' : 'Show example',
                  border: PlColors.peachBorder,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: <Widget>[
              for (int i = 0; i < c.items.length; i++) ...<Widget>[
                Expanded(
                  child: PlChip(
                    c.items[i].text,
                    subtitle: c.items[i].subtitle,
                    tone: _mic == _MicState.validated || i == 0
                        ? PlTone.selected
                        : PlTone.neutral,
                  ),
                ),
                if (i < c.items.length - 1) SizedBox(width: 6.w),
              ],
            ],
          ),
          if (_showExample && c.cue != null) ...<Widget>[
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: PlColors.peachBorder),
              ),
              child: Text(c.cue!, style: PlText.body(size: 11.5)),
            ),
          ],
        ],
      ),
    );
  }

  // -- mic / result ---------------------------------------------------------

  Widget _micCard(PlOralChallenge c) {
    final bool recording = _mic == _MicState.recording;
    final bool inline = c.layout == PlOralLayout.picture;
    final Widget mic = AnimatedBuilder(
      animation: _pulse,
      builder: (BuildContext context, Widget? child) {
        final double ring = recording ? 8 + 10 * _pulse.value : 6;
        return Container(
          padding: EdgeInsets.all(ring.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: recording ? const Color(0x449DF06A) : Colors.transparent,
            border: Border.all(
              color: recording
                  ? PlColors.lime
                  : (c.layout == PlOralLayout.prompt
                        ? PlColors.border
                        : Colors.transparent),
              width: 1.4,
            ),
          ),
          child: child,
        );
      },
      child: PlPressable(
        onTap: _record,
        child: Container(
          width: inline ? 48.w : 64.w,
          height: inline ? 48.w : 64.w,
          decoration: plChunky(
            fill: PlColors.lime,
            border: PlColors.darkGreen,
            shadow: PlColors.darkGreen,
            radius: 40,
            depth: 4,
          ),
          child: Icon(
            recording ? Icons.graphic_eq_rounded : Icons.mic_rounded,
            size: (inline ? 22 : 28).sp,
            color: PlColors.darkGreen,
          ),
        ),
      ),
    );

    final String title = recording ? 'Listening…' : c.micTitle;
    final String subtitle = recording
        ? 'Keep going — tap stops automatically'
        : c.micSubtitle;

    if (inline) {
      return PlCard(
        key: const ValueKey<String>('mic'),
        radius: 40,
        child: Row(
          children: <Widget>[
            mic,
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: PlText.body(size: 13, weight: FontWeight.w800),
                  ),
                  Text(subtitle, style: PlText.caption(size: 10)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return PlCard(
      key: const ValueKey<String>('mic'),
      radius: 28,
      padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 14.w),
      child: Column(
        children: <Widget>[
          mic,
          SizedBox(height: 10.h),
          Text(title, style: PlText.body(size: 13, weight: FontWeight.w800)),
          SizedBox(height: 2.h),
          Text(
            subtitle,
            style: PlText.caption(size: 10),
            textAlign: TextAlign.center,
          ),
          if (!recording) ...<Widget>[
            SizedBox(height: 10.h),
            GestureDetector(
              onTap: _skip,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: plChunky(fill: PlColors.chip, radius: 20, depth: 2),
                child: Text(
                  'Can’t speak right now?',
                  style: PlText.body(
                    size: 11,
                    weight: FontWeight.w800,
                    color: PlColors.darkGreen,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resultCard(PlOralChallenge c, bool ok) {
    final PlTone tone = ok ? PlTone.correct : PlTone.incorrect;
    return Container(
      key: ValueKey<bool>(ok),
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: tone.decoration(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                ok ? 'YOUR RESPONSE IS VALIDATED' : 'RESPONSE NEEDED',
                style: PlText.label(
                  color: ok ? PlColors.deepText : PlColors.red,
                  size: 9,
                ),
              ),
              const Spacer(),
              PlStatusIcon(correct: ok, size: 16),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            ok ? '“${c.transcript}”' : 'Skipped — no audio recorded.',
            style: PlText.body(
              size: 14,
              weight: FontWeight.w800,
              color: tone.text,
            ),
          ),
          Divider(
            height: 16.h,
            color: ok ? PlColors.paleGreenBorder : PlColors.redBorder,
          ),
          Row(
            children: <Widget>[
              Icon(Icons.graphic_eq_rounded, size: 14.sp, color: tone.text),
              SizedBox(width: 4.w),
              Text(
                ok ? '0:04 · Natural rhythm' : 'Try again on your next run',
                style: PlText.caption(size: 10, color: tone.text),
              ),
              const Spacer(),
              PlPill(
                ok ? '96% match' : '0% match',
                fill: ok ? PlColors.lime : Colors.white,
                border: ok ? PlColors.lime : PlColors.redBorder,
                color: ok ? PlColors.deepText : PlColors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
