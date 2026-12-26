import 'dart:async';

import 'package:get/get.dart';

import '../../../core/services/api_error_handler.dart';
import '../../webinar/models/webinar_models.dart';
import '../../webinar/services/webinar_api_service.dart';
import '../controllers/home_controller.dart';
import '../models/home_models.dart';

/// Loads the webinar card on the redesigned Home screen.
///
/// The Home dashboard only knows scheduled webinars, so a running one is
/// looked up here first.
class HomeWebinarController extends GetxController {
  HomeWebinarController({
    required WebinarApiService webinarApiService,
    required HomeController homeController,
  }) : _webinarApiService = webinarApiService,
       _homeController = homeController;

  final WebinarApiService _webinarApiService;
  final HomeController _homeController;

  /// The live webinar, else the next upcoming one, else null.
  final Rxn<WebinarItemModel> webinar = Rxn<WebinarItemModel>();

  Worker? _dashboardWorker;
  bool _isLoading = false;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadWebinar());

    // Home already refreshes after lessons, app resume and pull-to-refresh.
    _dashboardWorker = ever<HomeDashboardModel>(
      _homeController.dashboard,
      (_) => unawaited(loadWebinar()),
    );
  }

  Future<void> loadWebinar() async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      final ApiResult<WebinarItemModel?> result =
          await ApiErrorHandler.call<WebinarItemModel?>(
            _fetchNextWebinar,
            showError: false,
          );
      if (!isClosed && result.isSuccess) webinar.value = result.data;
    } finally {
      _isLoading = false;
    }
  }

  Future<WebinarItemModel?> _fetchNextWebinar() async {
    final WebinarListResponseModel live = await _webinarApiService
        .getLiveWebinars(limit: 1);
    if (live.webinars.isNotEmpty) return live.webinars.first;

    final WebinarListResponseModel upcoming = await _webinarApiService
        .getUpcomingWebinars(limit: 1);
    return upcoming.webinars.firstOrNull;
  }

  @override
  void onClose() {
    _dashboardWorker?.dispose();
    super.onClose();
  }
}
