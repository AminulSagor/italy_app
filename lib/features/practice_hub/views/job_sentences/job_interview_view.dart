import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/models/learning_activity_models.dart';
import '../../../../core/widgets/learning_activity_page_scope.dart';
import '../../controllers/job_sentences_controller.dart';
import '../../models/job_track_models.dart';
import '_widgets/job_intro_video_card.dart';
import '_widgets/job_redesign_widgets.dart';

/// Interview guide of a career track: video, sample sentences, the full
/// sentence list and the PDF. Parts the admin has not added are left out.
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
    final JobModuleModel? module = interview.module;
    final bool hasSentences = module != null && module.sentenceCount > 0;

    return <Widget>[
      Text(
        details.title.toUpperCase(),
        style: jobRedesignText(
          11,
          weight: FontWeight.w700,
          color: JobRedesignColors.green,
        ),
      ),
      if (interview.heading.isNotEmpty)
        Text(
          interview.heading,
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
      if (interview.videoFileId.isNotEmpty) ...<Widget>[
        SizedBox(height: 14.w),
        _InterviewVideo(
          key: ValueKey<String>(interview.videoFileId),
          videoId: interview.videoFileId,
          title: interview.videoTitle,
        ),
      ],
      if (hasSentences) ...<Widget>[
        SizedBox(height: 16.w),
        Text(
          module.name,
          style: jobRedesignText(18, weight: FontWeight.w800),
        ),
        SizedBox(height: 8.w),
        for (final JobInterviewSentenceModel sentence
            in interview.previewSentences) ...<Widget>[
          _PreviewSentence(sentence: sentence),
          SizedBox(height: 8.w),
        ],
        SizedBox(height: 4.w),
        _ActionCard(
          icon: Icons.article_outlined,
          title: 'বাক্য ও অডিও দেখুন',
          subtitle: "Apri l'elenco audio",
          color: const Color(0xFFDFF0D6),
          onTap: controller.openInterviewSentences,
        ),
      ],
      if (details.theoryResource?.isAvailable ?? false) ...<Widget>[
        SizedBox(height: 12.w),
        _ActionCard(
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
    required this.title,
    super.key,
  });

  final String videoId;
  final String title;

  @override
  State<_InterviewVideo> createState() => _InterviewVideoState();
}

class _InterviewVideoState extends State<_InterviewVideo> {
  bool _isOpened = false;

  @override
  Widget build(BuildContext context) {
    if (_isOpened) {
      return JobIntroVideoCard(
        videoId: widget.videoId,
        loadVideoAccess:
            Get.find<JobSentencesController>().loadInterviewVideoAccess,
        initialProgressPercent: 0,
        autoPlay: true,
        // Watch progress is stored only for the track's introduction video.
        onProgress: (_, _) {},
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
            widget.title,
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

class _PreviewSentence extends StatelessWidget {
  const _PreviewSentence({required this.sentence});

  final JobInterviewSentenceModel sentence;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            sentence.italianSentence,
            style: jobRedesignText(14, weight: FontWeight.w800),
          ),
          if (sentence.bengaliTranslation.isNotEmpty) ...<Widget>[
            SizedBox(height: 2.w),
            Text(
              sentence.bengaliTranslation,
              style: jobRedesignText(12, color: JobRedesignColors.mutedText),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color = Colors.white,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return JobRedesignCard(
      color: color,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: JobRedesignColors.softGreen,
              borderRadius: BorderRadius.circular(10.w),
            ),
            child: Icon(icon, size: 21.w, color: JobRedesignColors.green),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: jobRedesignText(16, weight: FontWeight.w800),
                ),
                Text(
                  subtitle,
                  style: jobRedesignText(
                    12,
                    color: JobRedesignColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null) ...<Widget>[
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.w),
              decoration: BoxDecoration(
                color: JobRedesignColors.softGreen,
                borderRadius: BorderRadius.circular(8.w),
              ),
              child: Text(
                badge!,
                style: jobRedesignText(
                  11,
                  weight: FontWeight.w800,
                  color: JobRedesignColors.green,
                ),
              ),
            ),
          ],
          SizedBox(width: 6.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 24.w,
            color: JobRedesignColors.green,
          ),
        ],
      ),
    );
  }
}
