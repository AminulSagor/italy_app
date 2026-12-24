import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/core/services/api_client.dart';
import 'package:italir_pothe/features/home/services/home_api_service.dart';

class _FakeApiClient implements ApiClient {
  _FakeApiClient(Map<String, Map<String, dynamic>> responses) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          requests.add(options.path);
          final Map<String, dynamic>? data = responses[options.path];
          if (data == null) {
            handler.reject(DioException(requestOptions: options));
          } else {
            handler.resolve(
              Response<dynamic>(requestOptions: options, data: data),
            );
          }
        },
      ),
    );
  }

  @override
  final Dio dio = Dio();
  final List<String> requests = <String>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const String home = '/home/dashboard';
  const String today = '/daily-challenges/today';

  test('uses the XP on the dashboard without another request', () async {
    final _FakeApiClient client = _FakeApiClient(<String, Map<String, dynamic>>{
      home: <String, dynamic>{'totalXp': 0},
    });
    final Map<String, dynamic> json = await HomeApiService(
      apiClient: client,
    ).fetchDashboardJson();
    expect(json['totalXp'], 0);
    expect(client.requests, <String>[home]);
  });

  test('asks for the XP when an older server omits it', () async {
    final _FakeApiClient client = _FakeApiClient(<String, Map<String, dynamic>>{
      home: <String, dynamic>{'streakDays': 1},
      today: <String, dynamic>{'totalXp': 340},
    });
    final Map<String, dynamic> json = await HomeApiService(
      apiClient: client,
    ).fetchDashboardJson();
    expect(json, <String, dynamic>{'streakDays': 1, 'totalXp': 340});
  });

  test('still loads Home when the XP request fails', () async {
    final _FakeApiClient client = _FakeApiClient(<String, Map<String, dynamic>>{
      home: <String, dynamic>{'streakDays': 1},
    });
    final Map<String, dynamic> json = await HomeApiService(
      apiClient: client,
    ).fetchDashboardJson();
    expect(json, <String, dynamic>{'streakDays': 1});
  });
}
