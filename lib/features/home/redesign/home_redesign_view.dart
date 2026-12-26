import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/redesign_surface.dart';
import '../../../routes/app_routes.dart';
import '../../practice_hub/controllers/practice_hub_controller.dart';
import '../controllers/home_controller.dart';
import '../models/home_models.dart';
import 'home_courses_controller.dart';
import 'home_redesign_content.dart';
import 'home_webinar_controller.dart';

/// Connects the redesigned Home screen to the existing app features.
class HomeRedesignView extends GetView<HomeController> {
  const HomeRedesignView({required this.errorBannerBuilder, super.key});

  final Widget Function(String message) errorBannerBuilder;

  /// Used until the feature behind a Home card has its own screen.
  void _openComingSoon(String title) =>
      unawaited(Get.to<void>(() => ComingSoonView(title: title)));

  void _openGuideVideo() {
    final HomeToolModel? guideVideo = controller.dashboard.value.quickTools
        .firstWhereOrNull(
          (HomeToolModel tool) => tool.type == HomeToolType.guideVideo,
        );
    if (guideVideo == null) {
      _openComingSoon('hr_watch_videos'.tr);
    } else {
      controller.openQuickTool(guideVideo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final HomeCoursesController coursesController =
        Get.find<HomeCoursesController>();
    final HomeWebinarController webinarController =
        Get.find<HomeWebinarController>();

    return ColoredBox(
      color: RedesignColors.background,
      child: Obx(() {
        final bool hasLoadedOnce = controller.hasLoadedOnce.value;
        final String errorMessage = controller.errorMessage.value.trim();

        return HomeRedesignContent(
          data: controller.dashboard.value,
          courses: coursesController.carouselCourses,
          webinar: webinarController.webinar.value,
          now: DateTime.now(),
          isInitialLoading: controller.isInitialLoading,
          isRefreshing: controller.isRefreshing.value,
          banner: hasLoadedOnce && errorMessage.isNotEmpty
              ? errorBannerBuilder(errorMessage)
              : null,
          actions: HomeRedesignActions(
            onRefresh: controller.refreshDashboard,
            onViewAllCourses: () => Get.toNamed<void>(AppRoutes.courseCatalog),
            onCourse: (course) =>
                unawaited(coursesController.openCourse(course)),
            onPlayAndLearn: () => _openComingSoon('hr_play_learn'.tr),
            onImportantVerbs: () =>
                Get.find<PracticeHubController>().onImportantVerbsTap(),
            onSurvivalItalian: () =>
                Get.find<PracticeHubController>().onSurvivalItalianTap(),
            onCareerTracks: controller.openCareerTracks,
            onCefrTest: () => _openComingSoon('hr_cefr_test'.tr),
            onCils: () => _openComingSoon('CILS'),
            onDailyStreak: () => Get.toNamed<void>(AppRoutes.dailyStreak),
            onDailyChallenges: controller.openDailyChallenges,
            onWebinar: controller.openWebinars,
            onWhatsApp: () => unawaited(controller.openWhatsAppSupport()),
            onWatchVideos: _openGuideVideo,
          ),
        );
      }),
    );
  }
}
