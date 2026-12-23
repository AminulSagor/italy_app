import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../../core/services/api_client.dart';
import '../../../core/utils/local_date.dart';
import '../models/home_models.dart';

class HomeApiService {
  HomeApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> fetchDashboardJson() async {
    final Response<dynamic> response = await _apiClient.dio.get(
      '/home/dashboard',
      queryParameters: <String, dynamic>{
        'weekStart': _currentWeekStart(),
        'activityDate': formatLocalDate(DateTime.now()),
      },
    );

    final Map<String, dynamic> json = _responseMap(response);
    if (json['totalXp'] != null) return json;

    final int? totalXp = await _fetchTotalXp();
    return <String, dynamic>{...json, 'totalXp': ?totalXp};
  }

  /// Servers without `totalXp` on the dashboard still report it here. Home
  /// must keep working when this extra request fails.
  Future<int?> _fetchTotalXp() async {
    try {
      final Response<dynamic> response = await _apiClient.dio.get(
        '/daily-challenges/today',
        queryParameters: <String, dynamic>{
          'date': formatLocalDate(DateTime.now()),
        },
      );
      return (_responseMap(response)['totalXp'] as num?)?.toInt();
    } catch (_) {
      return null;
    }
  }

  Future<HomeDashboardModel> fetchDashboard() async {
    final Map<String, dynamic> json = await fetchDashboardJson();

    return HomeDashboardModel.fromJson(json);
  }

  Map<String, dynamic> _responseMap(Response<dynamic> response) {
    final dynamic data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw DioException(
      requestOptions: response.requestOptions,
      message: 'response_is_not_a_valid_json_object_1'.tr,
    );
  }

  String _currentWeekStart() {
    final DateTime now = DateTime.now();
    final DateTime monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - DateTime.monday));
    return formatLocalDate(monday);
  }
}
