import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../data/cefr_dummy_data.dart';
import '../models/cefr_models.dart';
import 'widgets/cefr_common.dart';
import 'widgets/cefr_questions.dart';

/// Stage 2 · the 30 language questions, one per page.
class CefrQuestionView extends StatelessWidget {
  const CefrQuestionView({super.key});

  @override
  Widget build(BuildContext context) {
    final CefrTestController c = cefrFind(CefrTestController.new);
    return Obx(() {
      final int i = c.questionIndex.value;
      final int total = c.questions.length;
      final CefrQuestion q = c.currentQuestion;
      final bool last = c.isLastQuestion;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? _) {
          if (!didPop) _confirmExit(context, c);
        },
        child: CefrScaffold(
          top: Column(
            children: <Widget>[
              CefrTopBar(
                title: CefrDummyData.questionsHeader,
                leadingIcon: Icons.close_rounded,
                onLeading: () => _confirmExit(context, c),
              ),
              SizedBox(height: 6.h),
              PlProgressBar(value: (i + 1) / total, height: 7),
              SizedBox(height: 6.h),
              Row(
                children: <Widget>[
                  Text(
                    'Question ${i + 1} of $total',
                    style: PlText.body(size: 10.5, weight: FontWeight.w700),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: CefrToneChip(
                        q.category,
                        tone: q.categoryTone,
                        size: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Padding(
            padding: EdgeInsets.only(top: 24.h),
            child: KeyedSubtree(
              key: ValueKey<int>(i),
              child: buildCefrQuestion(q, c.setQuestionComplete),
            ),
          ),
          bottom: CefrContinueButton(
            enabled: c.questionComplete.value,
            label: last ? 'Finish Section' : 'Continue',
            icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
            helper: q.footer,
            onTap: () {
              FocusScope.of(context).unfocus();
              c.nextQuestion();
            },
          ),
        ),
      );
    });
  }

  void _confirmExit(BuildContext context, CefrTestController c) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Leave the level test?', style: PlText.title(size: 17)),
        content: Text(
          'Your answers so far won’t be saved.',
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
