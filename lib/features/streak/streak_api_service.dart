import 'package:dio/dio.dart';

import '../../core/services/api_client.dart';
import '../../core/utils/local_date.dart';
import '../practice_hub/models/daily_challenge_models.dart';
import 'streak_models.dart';

class StreakApiService {
  StreakApiService({required this._apiClient});

  final ApiClient _apiClient;

  Future<DailyChallengeDashboardModel> fetchToday(DateTime today) async {
    final Response<dynamic> response = await _apiClient.dio.get(
      '/daily-challenges/today',
      queryParameters: <String, dynamic>{'date': formatLocalDate(today)},
    );
    return DailyChallengeDashboardModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  /// Spends [freezeCount] Streak Freezes to bring back the lost streak.
  Future<void> restoreStreak({
    required int freezeCount,
    required DateTime today,
  }) async {
    await _apiClient.dio.post<dynamic>(
      '/daily-challenges/streak/restore',
      data: <String, dynamic>{
        'freezeCount': freezeCount,
        'challengeDate': formatLocalDate(today),
      },
    );
  }

  /// Returns null when the server does not have this endpoint yet.
  Future<Map<DateTime, StreakHistoryDay>?> fetchHistory({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final Response<dynamic> response = await _apiClient.dio.get(
        '/daily-challenges/streak-history',
        queryParameters: <String, dynamic>{
          'from': formatLocalDate(from),
          'to': formatLocalDate(to),
        },
      );
      final dynamic days = (response.data as Map)['days'];
      return <DateTime, StreakHistoryDay>{
        if (days is List)
          for (final Map<dynamic, dynamic> day in days.whereType<Map>())
            if (DateTime.tryParse(day['date']?.toString() ?? '')
                case final DateTime date)
              StreakCalendar.dateOnly(date): StreakHistoryDay.fromJson(
                Map<String, dynamic>.from(day),
              ),
      };
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
