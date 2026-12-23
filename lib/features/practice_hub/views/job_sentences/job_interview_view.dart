import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/job_sentences_controller.dart';
import '../../models/job_track_models.dart';
import '_widgets/job_intro_video_card.dart';
import '_widgets/job_redesign_widgets.dart';

/// Opened from a career track's dark green card: the introduction video, its
/// sentences and the track's PDF. Parts the admin has not added are left out.
class JobInterviewView extends GetView<JobSentencesController> {
  const JobInterviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return LearningActivityPageScope(
      activityKind: LearningActivityKind.jobSentences,
      sourceId: 'job_interview_view',
      child: Obx(() {
        final JobCareerTrackDetailsModel? details =
            controller.trackDetails.value;
        final JobInterviewModel? interview = details?.interview;

        return JobRedesignPage(
          title: interview?.title ?? '',
          onRefresh: () => controller.loadCareerTrackDetails(showError: false),
          children: details == null || interview == null
              ? const <Widget>[]
              : _content(details, interview),
        );
      }),
    );
  }

  List<Widget> _content(
    JobCareerTrackDetailsModel details,
    JobInterviewModel interview,
  ) {
    final JobMediaFileModel? video = details.introVideo;
    final bool hasSentences = (interview.module?.sentenceCount ?? 0) > 0;

    return <Widget>[
      Text(
        details.title.toUpperCase(),
        style: jobRedesignText(
          11,
          weight: FontWeight.w700,
          color: JobRedesignColors.green,
        ),
      ),
      Text(
        'Il colloquio di lavoro',
        style: jobRedesignText(24, weight: FontWeight.w800, height: 1.25),
      ),
      if (interview.descriptionBn.isNotEmpty) ...<Widget>[
        SizedBox(height: 4.w),
        Text(
          interview.descriptionBn,
          style: jobRedesignText(
            14,
            color: JobRedesignColors.mutedText,
            height: 1.45,
          ),
        ),
      ],
      if (video != null) ...<Widget>[
        SizedBox(height: 14.w),
        _InterviewVideo(
          key: ValueKey<String>(video.id),
          videoId: video.id,
          watchedPercent: details.trackProgress.videoWatchPercent,
        ),
      ],
      if (hasSentences) ...<Widget>[
        SizedBox(height: 16.w),
        JobActionCard(
          icon: Icons.article_outlined,
          title: 'বাক্য ও অডিও দেখুন',
          subtitle: "Apri l'elenco audio",
          color: const Color(0xFFDFF0D6),
          onTap: controller.openInterviewSentences,
        ),
      ],
      if (details.theoryResource?.isAvailable ?? false) ...<Widget>[
        SizedBox(height: 12.w),
        JobActionCard(
          icon: Icons.description_outlined,
          title: 'Apri la guida PDF',
          subtitle: 'সম্পূর্ণ নির্দেশিকা খুলুন',
          badge: 'PDF',
          onTap: controller.openTheoryBook,
        ),
      ],
    ];
  }
}

/// Shows the designed cover until it is tapped, then the shared HLS player.
class _InterviewVideo extends StatefulWidget {
  const _InterviewVideo({
    required this.videoId,
    required this.watchedPercent,
    super.key,
  });

  final String videoId;
  final int watchedPercent;

  @override
  State<_InterviewVideo> createState() => _InterviewVideoState();
}

class _InterviewVideoState extends State<_InterviewVideo> {
  bool _isOpened = false;

  @override
  Widget build(BuildContext context) {
    if (_isOpened) {
      final JobSentencesController controller =
          Get.find<JobSentencesController>();

      return JobIntroVideoCard(
        videoId: widget.videoId,
        loadVideoAccess: controller.loadCareerTrackVideoAccess,
        initialProgressPercent: widget.watchedPercent,
        autoPlay: true,
        onProgress: (int percent, int seconds) {
          controller.recordVideoProgress(
            watchedPercent: percent,
            timeSpentSeconds: seconds,
          );
        },
      );
    }

    return JobRedesignCard(
      color: JobRedesignColors.darkGreen,
      borderColor: JobRedesignColors.darkGreen,
      padding: EdgeInsets.fromLTRB(12.w, 10.w, 12.w, 10.w),
      onTap: () => setState(() => _isOpened = true),
      child: Column(
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6.w),
              ),
              child: Text(
                'VIDEO GUIDA',
                style: jobRedesignText(
                  10,
                  weight: FontWeight.w700,
                  color: const Color(0xFFCFEFBB),
                ),
              ),
            ),
          ),
          SizedBox(height: 18.w),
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
          SizedBox(height: 14.w),
          Text(
            'Come prepararsi',
            textAlign: TextAlign.center,
            style: jobRedesignText(
              18,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.w),
          Row(
            children: <Widget>[
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F7D6),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Container(
                  height: 2.w,
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.w),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '0:00',
                style: jobRedesignText(
                  11,
                  weight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Icon(Icons.fullscreen_rounded, size: 20.w, color: Colors.white),
            ],
          ),
        ],
      ),
    );
  }
}
