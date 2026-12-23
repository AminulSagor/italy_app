import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/play_learn_controller.dart';
import '../models/play_learn_models.dart';
import '../play_learn_style.dart';
import 'challenges/listening_challenges.dart';
import 'challenges/oral_challenges.dart';
import 'challenges/pl_challenge_base.dart';
import 'challenges/reading_challenges.dart';
import 'challenges/writing_challenges.dart';
import 'widgets/pl_common.dart';

class PlayLearnSessionView extends GetView<PlayLearnController> {
  const PlayLearnSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlColors.background,
      resizeToAvoidBottomInset: true,
      body: Obx(() {
        if (controller.sessionChallenges.isEmpty) {
          return const SizedBox.shrink();
        }
        final PlChallenge challenge = controller.current;
        final PlAnswerPhase phase = controller.phase.value;
        final bool locked = phase != PlAnswerPhase.answering;

        return Column(
          children: <Widget>[
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                      child: PlSessionTopBar(
                        progress: controller.sessionProgress,
                        xp: challenge.xp,
                        onClose: () => _confirmExit(context),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: KeyedSubtree(
                            key: ValueKey<String>(
                              '${controller.index.value}-${challenge.id}',
                            ),
                            child: _body(challenge, locked),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (Widget child, Animation<double> a) =>
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
              child: locked
                  ? PlFeedbackSheet(
                      key: const ValueKey<String>('sheet'),
                      correct: phase == PlAnswerPhase.correct,
                      title: phase == PlAnswerPhase.correct
                          ? challenge.successTitle
                          : 'Not quite!',
                      detail: phase == PlAnswerPhase.correct
                          ? challenge.successDetail
                          : challenge.failDetail,
                      xp: challenge.xp,
                      onContinue: controller.continueNext,
                    )
                  : Container(
                      key: const ValueKey<String>('check'),
                      color: PlColors.background,
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        8.h,
                        16.w,
                        12.h + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: PlButton(
                        label: challenge.checkLabel,
                        icon:
                            challenge.checkLabel.startsWith('Finish') ||
                                challenge.checkLabel.startsWith('Complete')
                            ? Icons.check_circle_rounded
                            : Icons.arrow_forward_rounded,
                        onTap: controller.hasAnswer.value
                            ? controller.check
                            : null,
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _body(PlChallenge c, bool locked) {
    final PlAnswerCallback onAnswer = controller.setAnswer;
    return switch (c) {
      PlAudioMcqChallenge() => PlAudioMcqBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlSentenceMatchChallenge() => PlSentenceMatchBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlListenFillChallenge() => PlListenFillBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlSoundImageChallenge() => PlSoundImageBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlMatchPairsChallenge() => PlMatchPairsBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlTranscriptionChallenge() => PlTranscriptionBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlHotspotChallenge() => PlHotspotBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlClozeChallenge() => PlClozeBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlTimedSynonymChallenge() => PlTimedSynonymBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlSentenceOrderChallenge() => PlSentenceOrderBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlSpeedReadChallenge() => PlSpeedReadBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlReadingMcqChallenge() => PlReadingMcqBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlFreeWriteChallenge() => PlFreeWriteBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlWordBuildChallenge() => PlWordBuildBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlErrorSpotChallenge() => PlErrorSpotBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlRapidRecallChallenge() => PlRapidRecallBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      PlOralChallenge() => PlOralBody(
        challenge: c,
        locked: locked,
        onAnswer: onAnswer,
      ),
      _ => const SizedBox.shrink(),
    };
  }

  Future<void> _confirmExit(BuildContext context) async {
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(18.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('Leave this trail?', style: PlText.title(size: 18)),
              SizedBox(height: 6.h),
              Text(
                'Your progress in this run will be lost.',
                textAlign: TextAlign.center,
                style: PlText.caption(size: 12),
              ),
              SizedBox(height: 16.h),
              PlButton(
                label: 'Keep playing',
                icon: null,
                onTap: () => Navigator.of(context).pop(false),
              ),
              SizedBox(height: 10.h),
              PlButton(
                label: 'Leave',
                icon: null,
                style: PlButtonStyle.outline,
                onTap: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (leave ?? false) Get.back<void>();
  }
}
