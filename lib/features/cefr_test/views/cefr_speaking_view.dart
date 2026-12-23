import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../models/cefr_models.dart';
import 'widgets/cefr_common.dart';

/// Stage 1 · AI speaking assessment with a simulated listening orb.
class CefrSpeakingView extends StatefulWidget {
  const CefrSpeakingView({super.key});

  @override
  State<CefrSpeakingView> createState() => _CefrSpeakingViewState();
}

class _CefrSpeakingViewState extends State<CefrSpeakingView>
    with SingleTickerProviderStateMixin {
  final CefrTestController c = cefrFind(CefrTestController.new);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();
  Timer? _timer;
  int _seconds = 0;
  bool _listening = true;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    _seconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_listening) return;
      setState(() => _seconds++);
    });
  }

  void _togglePause() {
    setState(() => _listening = !_listening);
    if (_listening) {
      _pulse.repeat();
    } else {
      _pulse.stop();
    }
  }

  void _next() {
    c.nextSpeaking();
    if (!mounted) return;
    setState(() => _listening = true);
    _pulse.repeat();
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  String get _clock =>
      '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final int i = c.speakingIndex.value;
      final int total = c.speakingPrompts.length;
      final CefrSpeakingPrompt p = c.speakingPrompts[i];
      return CefrScaffold(
        scroll: false,
        top: Column(
          children: <Widget>[
            CefrTopBar(
              title: 'AI Speaking · ${i + 1} of $total',
              leadingIcon: Icons.close_rounded,
              onLeading: () => _confirmExit(context),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int s = 0; s < total; s++)
                  Container(
                    width: 26.w,
                    height: 4.h,
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    decoration: BoxDecoration(
                      color: s <= i ? PlColors.darkGreen : PlColors.track,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
              ],
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.only(top: 18.h, bottom: 8.h),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Colors.white, Color(0xFFF1F5EA)],
              ),
              borderRadius: BorderRadius.circular(26.r),
              border: Border.all(color: PlColors.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: Offset(0, 8.h),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'AI Examiner · ${p.topic}',
                  style: PlText.body(size: 11, weight: FontWeight.w700),
                ),
                SizedBox(height: 2.h),
                Text(_clock, style: PlText.caption(size: 11)),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    p.text,
                    key: ValueKey<int>(i),
                    textAlign: TextAlign.center,
                    style: PlText.title(size: 19).copyWith(height: 1.35),
                  ),
                ),
                const Spacer(),
                _Orb(animation: _pulse, active: _listening),
                SizedBox(height: 14.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _listening
                            ? PlColors.darkGreen
                            : PlColors.faintText,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      _listening ? 'Listening' : 'Paused',
                      style: PlText.body(size: 11, weight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  'Speak naturally in Italian when you’re ready.',
                  textAlign: TextAlign.center,
                  style: PlText.caption(size: 10.5),
                ),
              ],
            ),
          ),
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                PlCircleButton(
                  icon: Icons.volume_up_rounded,
                  size: 40,
                  onTap: () => Get.snackbar(
                    'Replaying question',
                    'The examiner repeats the prompt (demo).',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                  ),
                ),
                SizedBox(width: 22.w),
                PlPressable(
                  onTap: _togglePause,
                  child: Container(
                    width: 58.w,
                    height: 58.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PlColors.darkGreen,
                      border: Border.all(color: PlColors.lime, width: 2),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: PlColors.darkGreenShadow,
                          offset: Offset(0, 3.h),
                        ),
                      ],
                    ),
                    child: Icon(
                      _listening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                      size: 26.sp,
                      color: PlColors.lime,
                    ),
                  ),
                ),
                SizedBox(width: 22.w),
                PlCircleButton(
                  icon: Icons.arrow_forward_rounded,
                  size: 40,
                  onTap: _next,
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              _listening
                  ? 'Tap center orb to pause'
                  : 'Tap center orb to resume',
              style: PlText.caption(size: 10),
            ),
          ],
        ),
      );
    });
  }

  void _confirmExit(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Leave the level test?', style: PlText.title(size: 17)),
        content: Text(
          'Your progress in this test won’t be saved.',
          style: PlText.body(color: PlColors.mutedText),
        ),
        actions: <Widget>[
          TextButton(onPressed: Get.back, child: const Text('Stay')),
          TextButton(
            onPressed: () {
              Get.back<void>();
              c.exitTest();
            },
            child: const Text('Leave', style: TextStyle(color: PlColors.red)),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.animation, required this.active});

  final Animation<double> animation;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120.w,
      height: 120.w,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? _) {
          final double t = animation.value;
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              for (int ring = 0; ring < 3; ring++)
                Builder(
                  builder: (BuildContext context) {
                    final double phase = (t + ring / 3) % 1;
                    final double size = 60.w + 60.w * phase;
                    return Opacity(
                      opacity: active ? (1 - phase) * 0.6 : 0.25,
                      child: Container(
                        width: active ? size : 60.w + 20.w * ring,
                        height: active ? size : 60.w + 20.w * ring,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PlColors.limeShadow,
                            width: 1.2,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              Container(
                width: 56.w + (active ? 4.w * math.sin(t * 2 * math.pi) : 0),
                height: 56.w + (active ? 4.w * math.sin(t * 2 * math.pi) : 0),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[Color(0xFFE6F9D6), PlColors.lime],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
