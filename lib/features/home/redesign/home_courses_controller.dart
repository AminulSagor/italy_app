import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/api_error_handler.dart';
import '../../../routes/app_route_arguments.dart';
import '../../../routes/app_routes.dart';
import '../../courses/models/course_catalog_models.dart';
import '../../courses/models/course_models.dart';
import '../../courses/services/course_catalog_api_service.dart';
import '../controllers/home_controller.dart';
import '../models/home_models.dart';

/// Loads the course carousel on the redesigned Home screen.
class HomeCoursesController extends GetxController {
  HomeCoursesController({
    required CourseCatalogApiService courseCatalogApiService,
    required HomeController homeController,
  }) : _courseCatalogApiService = courseCatalogApiService,
       _homeController = homeController;

  static const int _carouselSize = 10;

  final CourseCatalogApiService _courseCatalogApiService;
  final HomeController _homeController;

  final RxList<CourseCardModel> _courses = <CourseCardModel>[].obs;
  Worker? _dashboardWorker;
  bool _isLoading = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadCourses());

    // Home already refreshes after lessons, app resume and pull-to-refresh.
    _dashboardWorker = ever<HomeDashboardModel>(
      _homeController.dashboard,
      (_) => unawaited(loadCourses()),
    );
  }

  Future<void> loadCourses() async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      final ApiResult<CourseCatalogPageModel> result =
          await ApiErrorHandler.call<CourseCatalogPageModel>(
            () => _courseCatalogApiService.fetchCourses(
              page: 1,
              limit: _carouselSize,
              includeUserAccess: true,
            ),
            showError: false,
          );
      if (!isClosed && result.isSuccess && result.data != null) {
        _courses.assignAll(result.data!.items);
      }
    } finally {
      _isLoading = false;
    }
  }

  /// Current course first, then started courses, then the rest.
  List<CourseCardModel> get carouselCourses =>
      orderCourses(_courses, _homeController.dashboard.value.currentChapter);

  static List<CourseCardModel> orderCourses(
    List<CourseCardModel> courses,
    HomeChapterModel? current,
  ) {
    int rank(CourseCardModel course) {
      if (current != null && course.id == current.courseId) return 0;
      if (course.progress > 0 && course.progress < 1) return 1;
      return 2;
    }

    return <CourseCardModel>[
      if (current != null &&
          !courses.any((CourseCardModel item) => item.id == current.courseId))
        CourseCardModel(
          id: current.courseId,
          courseId: current.courseId,
          chapterId: current.chapterId,
          title: current.courseTitle,
          subtitle: current.subtitle,
          progressLabel: current.progressLabel,
          progress: current.progress,
          statusLabel: '',
          state: CourseCardState.active,
          isEnrolled: true,
        ),
      for (int value = 0; value < 3; value++)
        ...courses.where((CourseCardModel item) => rank(item) == value),
    ];
  }

  Future<void> openCourse(CourseCardModel course) async {
    if (course.id == _homeController.dashboard.value.currentChapter?.courseId) {
      await _homeController.openCurrentChapter();
      return;
    }

    await Get.toNamed<void>(
      AppRoutes.courseDetail,
      arguments: CourseDetailRouteArguments(
        course: course,
        controllerTag:
            'course_${course.id}_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  void onClose() {
    _dashboardWorker?.dispose();
    super.onClose();
  }
}
