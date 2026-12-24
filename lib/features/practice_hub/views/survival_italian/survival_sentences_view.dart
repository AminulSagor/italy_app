import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/survival_guide_controller.dart';
import '../../models/survival_italian_models.dart';
import '../job_sentences/_widgets/job_redesign_widgets.dart';
import '_widgets/survival_page_message.dart';

/// Searchable sentences, read aloud by the phone's own Italian voice.
class SurvivalSentencesView extends StatelessWidget {
  const SurvivalSentencesView({required this.guideId, super.key});

  final String guideId;

  @override
  Widget build(BuildContext context) {
    final SurvivalGuideController controller =
        Get.find<SurvivalGuideController>(tag: guideId);

    return LearningActivityPageScope(
      activityKind: LearningActivityKind.survivalItalian,
      sourceId: 'survival_sentences_view',
      child: JobRedesignPage(
        title: controller.title,
        onRefresh: controller.loadSentences,
        children: <Widget>[
          _SearchField(controller: controller),
          SizedBox(height: 14.w),
          Obx(() => _list(controller)),
        ],
      ),
    );
  }

  Widget _list(SurvivalGuideController controller) {
    final List<SurvivalSentenceModel> sentences = controller.visibleSentences;
    final String speakingId = controller.speakingSentenceId.value;

    if (sentences.isEmpty) {
      if (controller.isSentencesLoading.value) {
        return const SurvivalPageLoading();
      }
      if (controller.sentencesError.value.isNotEmpty) {
        return SurvivalPageMessage(
          message: controller.sentencesError.value,
          onRetry: controller.loadSentences,
        );
      }
      return SurvivalPageMessage(message: 'no_sentences_match_your_search'.tr);
    }

    return Column(
      children: <Widget>[
        for (final SurvivalSentenceModel sentence in sentences)
          Padding(
            key: ValueKey<String>(sentence.id),
            padding: EdgeInsets.only(bottom: 10.w),
            child: _SentenceCard(
              sentence: sentence,
              isSpeaking: speakingId == sentence.id,
              onTap: () => controller.toggleSpeaking(sentence),
            ),
          ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final SurvivalGuideController controller;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.w),
      borderSide: const BorderSide(color: JobRedesignColors.border),
    );

    return TextField(
      controller: controller.searchController,
      onChanged: controller.onSearchChanged,
      cursorColor: JobRedesignColors.green,
      style: jobRedesignText(15),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(vertical: 12.w),
        hintText: 'gen_search_phrases'.tr,
        hintStyle: jobRedesignText(15, color: const Color(0xFF9AA39C)),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 22.w,
          color: JobRedesignColors.mutedText,
        ),
        suffixIcon: Obx(
          () => controller.searchQuery.value.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: controller.clearSearch,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20.w,
                    color: JobRedesignColors.mutedText,
                  ),
                ),
        ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: JobRedesignColors.green),
        ),
      ),
    );
  }
}

class _SentenceCard extends StatelessWidget {
  const _SentenceCard({
    required this.sentence,
    required this.isSpeaking,
    required this.onTap,
  });

  final SurvivalSentenceModel sentence;
  final bool isSpeaking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      borderColor: isSpeaking
          ? JobRedesignColors.green
          : JobRedesignColors.border,
      padding: EdgeInsets.all(14.w),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sentence.italianSentence,
                  style: jobRedesignText(
                    17,
                    weight: FontWeight.w800,
                    color: JobRedesignColors.green,
                  ),
                ),
                if (sentence.bengaliTranslation.isNotEmpty) ...<Widget>[
                  SizedBox(height: 4.w),
                  Text(
                    sentence.bengaliTranslation,
                    style: jobRedesignText(
                      14,
                      color: JobRedesignColors.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 42.w,
            height: 42.w,
            decoration: const BoxDecoration(
              color: JobRedesignColors.softGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
              size: 22.w,
              color: JobRedesignColors.green,
            ),
          ),
        ],
      ),
    );
  }
}
