import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/survival_guide_controller.dart';
import '../../models/survival_italian_models.dart';
import '../job_sentences/_widgets/job_intro_video_card.dart';
import '../job_sentences/_widgets/job_redesign_widgets.dart';
import '_widgets/survival_page_message.dart';

/// Opened from a situation card or the green introduction card: the video, its
/// sentences and the PDF. Parts the admin has not added are left out.
class SurvivalGuideView extends StatelessWidget {
  const SurvivalGuideView({required this.guideId, super.key});

  final String guideId;

  @override
  Widget build(BuildContext context) {
    final SurvivalGuideController controller =
        Get.find<SurvivalGuideController>(tag: guideId);

    return LearningActivityPageScope(
      activityKind: LearningActivityKind.survivalItalian,
      sourceId: 'survival_guide_view',
      child: Stack(
        children: <Widget>[
          Obx(() {
            final SurvivalSituationDetailModel? details =
                controller.details.value;

            return JobRedesignPage(
              title: details?.situation.title ?? controller.title,
              onRefresh: controller.loadDetails,
              children: details != null
                  ? _content(controller, details)
                  : <Widget>[
                      if (controller.isLoading.value)
                        const SurvivalPageLoading()
                      else
                        SurvivalPageMessage(
                          message: controller.error.value,
                          onRetry: controller.loadDetails,
                        ),
                    ],
            );
          }),
          Obx(
            () => controller.isOpeningPdf.value
                ? const ColoredBox(
                    color: Color(0x33000000),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: JobRedesignColors.green,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    SurvivalGuideController controller,
    SurvivalSituationDetailModel details,
  ) {
    final String? videoFileId = details.videoFileId;
    final String? subtitleBn = details.situation.subtitleBn;
    // The introduction's Bangla title already stands below its video title.
    final bool showsSubtitle =
        subtitleBn != null && !(controller.isMainGuide && videoFileId != null);

    return <Widget>[
      Text(
        'gen_survival_italian'.tr.toUpperCase(),
        style: jobRedesignText(
          11,
          weight: FontWeight.w700,
          color: JobRedesignColors.green,
        ),
      ),
      if (showsSubtitle) ...<Widget>[
        SizedBox(height: 4.w),
        Text(subtitleBn, style: jobRedesignText(15, weight: FontWeight.w700)),
      ],
      if (details.description != null) ...<Widget>[
        SizedBox(height: 4.w),
        Text(
          details.description!,
          style: jobRedesignText(
            14,
            color: JobRedesignColors.mutedText,
            height: 1.45,
          ),
        ),
      ],
      if (videoFileId != null) ...<Widget>[
        SizedBox(height: 14.w),
        _GuideVideo(
          key: ValueKey<String>(videoFileId),
          videoId: videoFileId,
          title: details.videoTitle,
          subtitleBn: details.videoTitleBn,
          controller: controller,
        ),
      ],
      if (details.sentenceCount > 0) ...<Widget>[
        SizedBox(height: 16.w),
        JobActionCard(
          icon: Icons.article_outlined,
          title: 'বাক্য ও অডিও দেখুন',
          subtitle: "Apri l'elenco audio",
          color: const Color(0xFFDFF0D6),
          onTap: controller.openSentences,
        ),
      ],
      if (details.resource != null) ...<Widget>[
        SizedBox(height: 12.w),
        JobActionCard(
          icon: Icons.description_outlined,
          title: 'Apri la guida PDF',
          subtitle: 'সম্পূর্ণ নির্দেশিকা খুলুন',
          badge: 'PDF',
          onTap: controller.openPdf,
        ),
      ],
    ];
  }
}

/// Shows a titled cover until it is tapped, then the shared HLS player.
class _GuideVideo extends StatefulWidget {
  const _GuideVideo({
    required this.videoId,
    required this.title,
    required this.subtitleBn,
    required this.controller,
    super.key,
  });

  final String videoId;
  final String? title;
  final String? subtitleBn;
  final SurvivalGuideController controller;

  @override
  State<_GuideVideo> createState() => _GuideVideoState();
}

class _GuideVideoState extends State<_GuideVideo> {
  bool _isOpened = false;

  @override
  Widget build(BuildContext context) {
    if (_isOpened) {
      return JobIntroVideoCard(
        videoId: widget.videoId,
        loadVideoAccess: widget.controller.loadVideoAccess,
        initialProgressPercent: 0,
        autoPlay: true,
        onProgress: widget.controller.onVideoProgress,
      );
    }

    return JobRedesignCard(
      color: JobRedesignColors.darkGreen,
      borderColor: JobRedesignColors.darkGreen,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.w),
      onTap: () => setState(() => _isOpened = true),
      child: Column(
        children: <Widget>[
          Container(
            width: 56.w,
            height: 56.w,
            decoration: const BoxDecoration(
              color: JobRedesignColors.lime,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 30.w,
              color: JobRedesignColors.darkGreen,
            ),
          ),
          if (widget.title != null) ...<Widget>[
            SizedBox(height: 14.w),
            Text(
              widget.title!,
              textAlign: TextAlign.center,
              style: jobRedesignText(
                18,
                weight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
          if (widget.subtitleBn != null) ...<Widget>[
            SizedBox(height: 4.w),
            Text(
              widget.subtitleBn!,
              textAlign: TextAlign.center,
              style: jobRedesignText(
                13,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
