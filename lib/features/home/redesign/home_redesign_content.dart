import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/widgets/redesign_surface.dart';
import '../../courses/models/course_models.dart';
import '../../webinar/models/webinar_models.dart';
import '../models/home_models.dart';
import '../widgets/home_dashboard_skeleton.dart';
import 'home_streak_week.dart';
import 'widgets/home_course_carousel.dart';
import 'widgets/home_skill_tiles.dart';
import 'widgets/home_streak_card.dart';
import 'widgets/home_support_cards.dart';
import 'widgets/home_webinar_card.dart';

class HomeRedesignActions {
  const HomeRedesignActions({
    required this.onRefresh,
    required this.onViewAllCourses,
    required this.onCourse,
    required this.onPlayAndLearn,
    required this.onImportantVerbs,
    required this.onSurvivalItalian,
    required this.onCareerTracks,
    required this.onCefrTest,
    required this.onCils,
    required this.onDailyStreak,
    required this.onDailyChallenges,
    required this.onWebinar,
    required this.onWhatsApp,
    required this.onWatchVideos,
  });

  final Future<void> Function() onRefresh;
  final VoidCallback onViewAllCourses;
  final ValueChanged<CourseCardModel> onCourse;
  final VoidCallback onPlayAndLearn;
  final VoidCallback onImportantVerbs;
  final VoidCallback onSurvivalItalian;
  final VoidCallback onCareerTracks;
  final VoidCallback onCefrTest;
  final VoidCallback onCils;
  final VoidCallback onDailyStreak;
  final VoidCallback onDailyChallenges;
  final VoidCallback onWebinar;
  final VoidCallback onWhatsApp;
  final VoidCallback onWatchVideos;
}

class HomeRedesignContent extends StatelessWidget {
  const HomeRedesignContent({
    required this.data,
    required this.courses,
    required this.actions,
    required this.now,
    this.webinar,
    this.isInitialLoading = false,
    this.isRefreshing = false,
    this.banner,
    super.key,
  });

  final HomeDashboardModel data;
  final List<CourseCardModel> courses;
  final HomeRedesignActions actions;
  final DateTime now;

  /// The card is hidden when there is no live or upcoming webinar.
  final WebinarItemModel? webinar;
  final bool isInitialLoading;
  final bool isRefreshing;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final HomeStreakWeek week = HomeStreakWeek.fromDashboard(data, now: now);

    return RefreshIndicator(
      color: RedesignColors.green,
      backgroundColor: Colors.white,
      onRefresh: actions.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.only(bottom: 28.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: 2,
              child: isRefreshing
                  ? const LinearProgressIndicator(
                      color: RedesignColors.green,
                      backgroundColor: Colors.transparent,
                    )
                  : null,
            ),
            if (banner != null)
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.w, 20.w, 4.w),
                child: banner,
              ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: TextButton(
                  onPressed: actions.onViewAllCourses,
                  style: TextButton.styleFrom(
                    foregroundColor: RedesignColors.darkGreen,
                    minimumSize: Size(48.w, 32.w),
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'hr_view_all'.tr,
                    style: TextStyle(
                      fontSize: 12.sp,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            if (courses.isNotEmpty) ...<Widget>[
              HomeCourseCarousel(
                courses: courses,
                onCourseTap: actions.onCourse,
              ),
              SizedBox(height: 24.w),
            ] else if (isInitialLoading) ...<Widget>[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: const HomeCurrentChapterSkeleton(),
              ),
              SizedBox(height: 24.w),
            ],
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  HomeWideTile(
                    title: 'hr_play_learn'.tr,
                    titleColor: const Color(0xFF0E2600),
                    icon: Icons.explore_rounded,
                    iconColors: const <Color>[
                      RedesignColors.darkGreen,
                      RedesignColors.green,
                    ],
                    colors: const <Color>[Color(0xFFBEF69E), Color(0xFFCEF8B5)],
                    edgeColor: const Color(0xFF92D96A),
                    arrow: const HomeRoundArrow(
                      icon: Icons.arrow_forward_rounded,
                      color: RedesignColors.darkGreen,
                      borderColor: Color(0xFFB7E89E),
                      size: 36,
                    ),
                    onTap: actions.onPlayAndLearn,
                  ),
                  SizedBox(height: 22.w),
                  _SectionTitle('gen_skill_builders'.tr),
                  SizedBox(height: 11.w),
                  HomeSkillBuilders(
                    onImportantVerbs: actions.onImportantVerbs,
                    onSurvivalItalian: actions.onSurvivalItalian,
                    onCareerTracks: actions.onCareerTracks,
                    onCefrTest: actions.onCefrTest,
                    onCils: actions.onCils,
                  ),
                  SizedBox(height: 22.w),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(child: _SectionTitle('hr_daily_streak'.tr)),
                      SizedBox(width: 8.w),
                      Text(
                        'hr_weekly_goal'.trParams(<String, String>{
                          'count': '${week.goalCount}',
                        }),
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.6,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w700,
                          color: week.isLost
                              ? const Color(0xFFB91C1C)
                              : const Color(0xFF6A3B00),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 11.w),
                  HomeStreakCard(
                    week: week,
                    streakDays: data.streakDays,
                    totalXp: data.totalXp,
                    onTap: actions.onDailyStreak,
                  ),
                  SizedBox(height: 20.w),
                  HomeChallengesTile(
                    challenges: data.dailyChallenges,
                    onTap: actions.onDailyChallenges,
                  ),
                  if (webinar != null) ...<Widget>[
                    SizedBox(height: 20.w),
                    HomeWebinarCard(
                      webinar: webinar!,
                      onTap: actions.onWebinar,
                    ),
                  ],
                  SizedBox(height: 20.w),
                  HomeHelpCard(
                    title: data.support.title,
                    onWhatsApp: actions.onWhatsApp,
                    onWatchVideos: actions.onWatchVideos,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 22.sp,
        height: 1.27,
        letterSpacing: -0.6,
        fontWeight: FontWeight.w800,
        color: RedesignColors.text,
      ),
    );
  }
}
