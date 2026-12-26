import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/models/rewarded_ads_models.dart';
import '../../../../core/widgets/ads/native_ad_slot.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/job_sentences_controller.dart';
import '../../models/job_track_models.dart';
import '_widgets/job_intro_video_card.dart';
import '_widgets/job_redesign_widgets.dart';
import '_widgets/job_track_card_palette.dart';
import 'job_details_view.dart' show jobModuleIcon;

/// Redesigned career track page. [JobDetailsView] is the previous version.
class JobDetailsRedesignView extends GetView<JobSentencesController> {
  const JobDetailsRedesignView({super.key});

  @override
  Widget build(BuildContext context) {
    return LearningActivityPageScope(
      activityKind: LearningActivityKind.jobSentences,
      sourceId: 'job_details_view',
      child: Obx(() {
        final JobCareerTrackDetailsModel? details =
            controller.trackDetails.value;
        final bool isLoading = controller.isTrackDetailsLoading.value;
        final String error = controller.trackDetailsError.value;

        return JobRedesignPage(
          title:
              details?.title ??
              controller.selectedTrack.value?.title ??
              'Career Track',
          onRefresh: () => controller.loadCareerTrackDetails(showError: false),
          children: details != null
              ? _content(details)
              : isLoading
              ? <Widget>[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 140.w),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: JobRedesignColors.green,
                      ),
                    ),
                  ),
                ]
              : <Widget>[
                  _Message(
                    message: error.isEmpty
                        ? 'career_track_details_are_unavailable'.tr
                        : error,
                    onRetry: () => controller.loadCareerTrackDetails(),
                  ),
                ],
        );
      }),
    );
  }

  List<Widget> _content(JobCareerTrackDetailsModel details) {
    final JobInterviewModel? interview = details.interview;

    return <Widget>[
      if (details.description.isNotEmpty) ...<Widget>[
        Text(
          details.description,
          style: jobRedesignText(
            14,
            color: JobRedesignColors.mutedText,
            height: 1.45,
          ),
        ),
        SizedBox(height: 12.w),
      ],
      _ProgressCard(
        progress: details.progress,
        onVideoTap: details.introVideo == null
            ? null
            : () => Get.to<void>(() => const _IntroVideoPage()),
      ),
      if (interview != null && interview.title.isNotEmpty) ...<Widget>[
        SizedBox(height: 14.w),
        _InterviewCard(interview: interview, onTap: controller.openInterview),
      ],
      SizedBox(height: 18.w),
      Text(
        'Parole e frasi di lavoro',
        style: jobRedesignText(18, weight: FontWeight.w800),
      ),
      SizedBox(height: 10.w),
      if (details.modules.isEmpty)
        _Message(message: 'no_sentence_modules_are_available_for_this_track'.tr)
      else
        _ModuleGrid(details: details, onTap: controller.openModule),
      SizedBox(height: 18.w),
      NativeAdSlot(
        placement: NativeAdPlacement.careerTrackDetail,
        slotId: 'career-track-detail:${details.id}',
      ),
    ];
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress, required this.onVideoTap});

  final JobLearningSummaryModel progress;
  final VoidCallback? onVideoTap;

  @override
  Widget build(BuildContext context) {
    final int percent = progress.completionPercent.clamp(0, 100).toInt();

    return JobRedesignCard(
      padding: EdgeInsets.fromLTRB(
        14.w,
        12.w,
        14.w,
        onVideoTap == null ? 14.w : 4.w,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${progress.learnedSentences} of '
                  '${progress.totalSentences} sentences learned',
                  style: jobRedesignText(15, weight: FontWeight.w800),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                '$percent%',
                style: jobRedesignText(
                  17,
                  weight: FontWeight.w800,
                  color: JobRedesignColors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(99.w),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 6.w,
              backgroundColor: const Color(0xFFE1EADD),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF55A630),
              ),
            ),
          ),
          if (onVideoTap != null)
            InkWell(
              onTap: onVideoTap,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10.w),
                child: Text(
                  'Video del percorso  ›',
                  style: jobRedesignText(
                    12,
                    weight: FontWeight.w800,
                    color: JobRedesignColors.green,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InterviewCard extends StatelessWidget {
  const _InterviewCard({required this.interview, required this.onTap});

  final JobInterviewModel interview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      color: JobRedesignColors.darkGreen,
      borderColor: JobRedesignColors.darkGreen,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.w),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: JobRedesignColors.lime,
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 26.w,
              color: JobRedesignColors.darkGreen,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'UNA GUIDA PER IL SETTORE',
                  style: jobRedesignText(
                    10,
                    weight: FontWeight.w700,
                    color: JobRedesignColors.lime,
                  ),
                ),
                SizedBox(height: 3.w),
                Text(
                  interview.title,
                  style: jobRedesignText(
                    19,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                if (interview.subtitleBn.isNotEmpty) ...<Widget>[
                  SizedBox(height: 4.w),
                  Text(
                    interview.subtitleBn,
                    style: jobRedesignText(
                      13,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 26.w,
            color: const Color(0xFFD6F5C2),
          ),
        ],
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.details, required this.onTap});

  final JobCareerTrackDetailsModel details;
  final void Function(JobModuleModel module) onTap;

  @override
  Widget build(BuildContext context) {
    final JobTrackCardPalette palette = jobTrackCardPalette(
      details.cardColor,
      fallback: const Color(0xFFB2D4FF),
    );
    // Grows the fixed row height with the reader's text size.
    final double textFactor = MediaQuery.textScalerOf(context).scale(14) / 14;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: details.modules.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: constraints.maxWidth >= 640 ? 3 : 2,
            mainAxisSpacing: 10.w,
            crossAxisSpacing: 10.w,
            mainAxisExtent: 142.w * (textFactor < 1 ? 1 : textFactor),
          ),
          itemBuilder: (BuildContext context, int index) {
            final JobModuleModel module = details.modules[index];
            return _ModuleCard(
              module: module,
              icon: jobModuleIcon(index),
              palette: palette,
              onTap: () => onTap(module),
            );
          },
        );
      },
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.icon,
    required this.palette,
    required this.onTap,
  });

  final JobModuleModel module;
  final IconData icon;
  final JobTrackCardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      color: palette.background,
      borderColor: palette.border,
      padding: EdgeInsets.fromLTRB(10.w, 10.w, 10.w, 9.w),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: palette.iconSurface,
              borderRadius: BorderRadius.circular(9.w),
            ),
            child: Icon(icon, size: 19.w, color: palette.accent),
          ),
          SizedBox(height: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Flexible(
                  child: Text(
                    module.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: jobRedesignText(
                      14,
                      weight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ),
                if (module.subtitleBn.isNotEmpty) ...<Widget>[
                  SizedBox(height: 2.w),
                  Text(
                    module.subtitleBn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: jobRedesignText(
                      12,
                      color: JobRedesignColors.mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 4.w),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${module.learnedSentenceCount}/${module.sentenceCount} '
              'sentences completed',
              maxLines: 1,
              style: jobRedesignText(
                11,
                weight: FontWeight.w800,
                color: palette.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The track's introduction video, opened from "Video del percorso".
class _IntroVideoPage extends GetView<JobSentencesController> {
  const _IntroVideoPage();

  @override
  Widget build(BuildContext context) {
    final JobCareerTrackDetailsModel? details = controller.trackDetails.value;
    final JobMediaFileModel? video = details?.introVideo;

    return LearningActivityPageScope(
      activityKind: LearningActivityKind.jobSentences,
      sourceId: 'job_intro_video_view',
      child: JobRedesignPage(
        title: details?.title ?? '',
        children: <Widget>[
          if (details != null && video != null)
            JobFullWidth(
              child: JobIntroVideoCard(
                videoId: video.id,
                loadVideoAccess: controller.loadCareerTrackVideoAccess,
                initialProgressPercent: details.trackProgress.videoWatchPercent,
                autoPlay: true,
                fullWidth: true,
                onProgress: (int percent, int seconds) {
                  controller.recordVideoProgress(
                    watchedPercent: percent,
                    timeSpentSeconds: seconds,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            message,
            textAlign: TextAlign.center,
            style: jobRedesignText(
              14,
              weight: FontWeight.w600,
              color: JobRedesignColors.mutedText,
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text('retry'.tr)),
        ],
      ),
    );
  }
}
