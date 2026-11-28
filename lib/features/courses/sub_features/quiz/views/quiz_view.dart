import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:italir_pothe/core/models/learning_activity_models.dart';
import 'package:italir_pothe/core/widgets/learning_activity_page_scope.dart';

import '../../../../../core/themes/app_colors.dart';
import '../../../../../core/themes/app_constants.dart';
import '../../../../../routes/app_route_arguments.dart';
import '../../../../../routes/app_routes.dart';
import '../controllers/quiz_controller.dart';
import '../models/quiz_models.dart';
import '../widgets/quiz_common_widgets.dart';
import '../widgets/quiz_panels.dart';
import '../widgets/quiz_result_widgets.dart';
import '../../../../../core/widgets/ads/adaptive_banner_ad_slot.dart';
import '../../../../../core/services/banner_ads/banner_ads_service.dart';

class QuizView extends StatelessWidget {
  final String controllerTag;
  final QuizController controller;

  const QuizView({
    super.key,
    required this.controllerTag,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _showQuitDialog();
      },
      child: LearningActivityPageScope(
        activityKind: LearningActivityKind.quiz,
        sourceId: 'quiz_view',
        child: Material(
          color: AppColors.coursesDetailBg,
          child: SafeArea(
            bottom: false,
            child: Obx(() {
              final QuizQuestionModel? question = controller.currentQuestion;
              final bool showWrongResult =
                  !controller.isExamMode && controller.showWrongResult;
              final double keyboardHeight = MediaQuery.viewInsetsOf(
                context,
              ).bottom;

              if (controller.isLoading.value && question == null) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                );
              }

              if (controller.shouldOpenCompletionAfterResume.value) {
                if (controller.lessonComplete.value != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _openCompletionAfterResume();
                  });
                }

                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                );
              }

              if (question == null) {
                return const SizedBox.shrink();
              }

              return Stack(
                children: <Widget>[
                  _QuizQuestionScrollContent(
                    questionId: question.id,
                    bottomReserve:
                        (showWrongResult ? 270.h : 150.h) + keyboardHeight,
                    topBar: QuizTopBar(
                      current: controller.currentIndex.value + 1,
                      total: controller.totalQuestions,
                      onCloseTap: _showQuitDialog,
                    ),
                    questionPanel: QuizQuestionPanel(
                      key: ValueKey<String>(question.id),
                      question: question,
                      selectedIndex: controller.selectedOptionIndex.value,
                      hasCheckedAnswer: controller.isExamMode
                          ? false
                          : controller.hasCheckedAnswer.value,
                      isAnswerCorrect: controller.isExamMode
                          ? false
                          : controller.isAnswerCorrect.value,
                      sentenceSelectedWords: controller.sentenceSelectedWords
                          .toList(),
                      listeningSelectedWords: controller.listeningSelectedWords
                          .toList(),
                      matchingRightOrder: controller.matchingRightOrder
                          .toList(),
                      matchingRightKeys: controller.matchingRightPairIdOrder
                          .toList(),
                      writingAnswerController:
                          controller.writingAnswerController,
                      onOptionTap: controller.selectOption,
                      onSentenceWordTap: controller.addSentenceWord,
                      onSentenceSelectedWordTap: controller.removeSentenceWord,
                      onListeningWordTap: controller.addListeningWord,
                      onListeningSelectedWordTap:
                          controller.removeListeningWord,
                      onMatchingRightReorder: controller.swapMatchingRight,
                      onAudioCompleted: () =>
                          unawaited(controller.recordCurrentAudioListened()),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SafeArea(
                      top: false,
                      child: QuizBottomAction(
                        isExamMode: controller.isExamMode,
                        showWrongResult: showWrongResult,
                        isLoading:
                            controller.isSubmittingAnswer.value ||
                            controller.isCompleting.value,
                        feedback: controller.isExamMode
                            ? null
                            : QuizWrongAnswerFeedback(
                                correctAnswer: controller.currentCorrectAnswer,
                              ),
                        onCheckTap: _handleCheckAnswer,
                        onNextTap: _goNext,
                        onSkipTap: _skipQuestion,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Future<void> _handleCheckAnswer() async {
    if (controller.isSubmittingAnswer.value || controller.isCompleting.value) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    if (controller.isExamMode) {
      if (!controller.hasCurrentAnswer) {
        Get.snackbar(
          'quiz'.tr,
          'please_select_an_answer'.tr,
          snackPosition: SnackPosition.BOTTOM,
          margin: EdgeInsets.all(16.w),
          duration: const Duration(seconds: 2),
        );
        return;
      }

      await controller.checkAnswer();

      if (!controller.hasCheckedAnswer.value) {
        return;
      }

      await _goNext();
      return;
    }

    final bool isCorrect = await controller.checkAnswer();

    if (!isCorrect) {
      return;
    }

    Get.bottomSheet<void>(
      QuizCorrectAnswerSheet(
        onContinueTap: () {
          Get.back<void>();
          _goNext();
        },
      ),
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.transparent,
    );
  }

  Future<void> _skipQuestion() async {
    if (!controller.isExamMode ||
        controller.isSubmittingAnswer.value ||
        controller.isCompleting.value) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    // Skipping does not submit an answer.
    await _goNext();
  }

  Future<void> _goNext() async {
    if (controller.isCompleting.value) {
      return;
    }

    final bool isFinished = controller.goNext();

    if (!isFinished) {
      return;
    }

    if (controller.isExamMode) {
      Get.back<bool>(result: true);
      return;
    }

    await controller.loadLessonComplete();

    // Do not open the completion page until the API result exists.
    if (controller.lessonComplete.value == null) {
      return;
    }

    final Object? routeResult = await Get.toNamed(
      AppRoutes.quizCompletion,
      arguments: QuizControllerRouteArguments(
        controllerTag: controllerTag,
        controller: controller,
      ),
    );

    if (routeResult == true) {
      Get.back<bool>(result: true);
    }
  }

  Future<void> _openCompletionAfterResume() async {
    if (!controller.shouldOpenCompletionAfterResume.value) {
      return;
    }

    controller.shouldOpenCompletionAfterResume.value = false;

    final Object? routeResult = await Get.toNamed(
      AppRoutes.quizCompletion,
      arguments: QuizControllerRouteArguments(
        controllerTag: controllerTag,
        controller: controller,
      ),
    );

    if (routeResult == true) {
      Get.back<bool>(result: true);
    }
  }

  Future<void> _showQuitDialog() async {
    final bool isResumableLessonQuiz =
        controller.hasApiLessonQuiz && !controller.isExamMode;

    await Get.dialog<void>(
      QuizExitConfirmationDialog(
        warningText: isResumableLessonQuiz
            ? 'exit_resumable_quiz_warning'.tr
            : 'quit_quiz_progress_warning'.tr,
        quitLabel: isResumableLessonQuiz ? 'exit_quiz'.tr : 'quit_quiz'.tr,
        onKeepGoingTap: () => Get.back<void>(),
        onQuitTap: () {
          Get.back<void>();
          Get.back<bool>(result: false);
        },
      ),
      barrierDismissible: false,
      barrierColor: AppColors.quizExitDialogOverlay,
    );
  }
}

class _QuizQuestionScrollContent extends StatefulWidget {
  const _QuizQuestionScrollContent({
    required this.questionId,
    required this.bottomReserve,
    required this.topBar,
    required this.questionPanel,
  });

  final String questionId;
  final double bottomReserve;
  final Widget topBar;
  final Widget questionPanel;

  @override
  State<_QuizQuestionScrollContent> createState() =>
      _QuizQuestionScrollContentState();
}

class _QuizQuestionScrollContentState
    extends State<_QuizQuestionScrollContent> {
  final GlobalKey _topBarKey = GlobalKey();
  final GlobalKey _questionPanelKey = GlobalKey();
  bool _showBanner = false;
  bool _measurementScheduled = false;
  double _viewportHeight = 0;

  @override
  void didUpdateWidget(covariant _QuizQuestionScrollContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionId != widget.questionId && _showBanner) {
      _showBanner = false;
    }
    _scheduleMeasurement();
  }

  void _scheduleMeasurement() {
    if (_measurementScheduled) return;
    _measurementScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurementScheduled = false;
      if (!mounted) return;
      final RenderBox? topBar =
          _topBarKey.currentContext?.findRenderObject() as RenderBox?;
      final RenderBox? panel =
          _questionPanelKey.currentContext?.findRenderObject() as RenderBox?;
      if (topBar == null || panel == null || _viewportHeight <= 0) return;

      final double baseContentHeight =
          16.h + topBar.size.height + 16.h + panel.size.height;
      final bool hasSpaceForBanner = BannerAdsService.hasSufficientLayoutSpace(
        viewportHeight: _viewportHeight,
        bottomReserve: widget.bottomReserve,
        contentHeight: baseContentHeight,
        bannerAllowance:
            BannerAdsService.maxInlineBannerHeight.toDouble() + 12.h,
      );
      if (hasSpaceForBanner != _showBanner) {
        setState(() => _showBanner = hasSpaceForBanner);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        _viewportHeight = constraints.maxHeight;
        _scheduleMeasurement();
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            kQuizHorizontalPadding.w,
            16.h,
            kQuizHorizontalPadding.w,
            widget.bottomReserve,
          ),
          child: Column(
            children: <Widget>[
              KeyedSubtree(key: _topBarKey, child: widget.topBar),
              SizedBox(height: 16.h),
              AdaptiveBannerAdSlot(
                visible: _showBanner,
                reserveSpaceWhileLoading: true,
                margin: EdgeInsets.only(bottom: 12.h),
              ),
              NotificationListener<SizeChangedLayoutNotification>(
                onNotification: (_) {
                  _scheduleMeasurement();
                  return false;
                },
                child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(
                    key: _questionPanelKey,
                    child: widget.questionPanel,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
