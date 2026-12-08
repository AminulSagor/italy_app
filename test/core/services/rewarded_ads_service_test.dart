import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/core/models/rewarded_ads_models.dart';
import 'package:italir_pothe/core/services/mobile_ads/mobile_ads_consent_service.dart';
import 'package:italir_pothe/core/services/rewarded_ads/rewarded_ads_service.dart';

class _CountingConsentService extends MobileAdsConsentService {
  int initializationCount = 0;

  @override
  Future<MobileAdsConsentService> init() async {
    initializationCount += 1;
    return this;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> configuration({bool adsEnabled = true}) =>
      <String, dynamic>{
        'adsEnabled': adsEnabled,
        'isAdFree': false,
        'dailyChallenge': <String, dynamic>{'remaining': 3, 'xp': 10},
        'calls': <String, dynamic>{
          'limitEnabled': false,
          'freeRemaining': 1,
          'credits': 0,
          'creditsPerAd': 3,
        },
        'cvCreditsPerAd': 1,
      };

  Dio mockDio(
    Future<Response<dynamic>> Function(RequestOptions options) responder,
  ) {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://staging.invalid'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions options, RequestInterceptorHandler handler) async {
              try {
                handler.resolve(await responder(options));
              } on DioException catch (error) {
                handler.reject(error);
              }
            },
      ),
    );
    return dio;
  }

  test('concurrent ad initialization is single-flight', () async {
    final _CountingConsentService consent = _CountingConsentService();
    final Dio dio = mockDio((RequestOptions options) async {
      return Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: 200,
        data: configuration(adsEnabled: false),
      );
    });
    final RewardedAdsService service = RewardedAdsService(
      dio: dio,
      mobileAdsConsentService: consent,
    );

    await Future.wait<RewardedAdsService>(<Future<RewardedAdsService>>[
      service.init(),
      service.init(),
      service.init(),
    ]);

    expect(consent.initializationCount, 1);
  });

  test(
    'debug confirmation succeeds through complete-test on staging',
    () async {
      late final Dio dio;
      dio = mockDio((RequestOptions options) async {
        if (options.path.endsWith('/complete-test')) {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 201,
            data: <String, dynamic>{'granted': true},
          );
        }
        return Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: configuration(),
        );
      });
      final RewardedAdsService service = RewardedAdsService(
        dio: dio,
        releaseModeOverride: false,
      );

      expect(
        await service.confirmRewardForTesting('session-1'),
        RewardedVerificationResult.granted,
      );
    },
  );

  test('debug confirmation against production handles 403 safely', () async {
    late final Dio dio;
    dio = mockDio((RequestOptions options) async {
      throw DioException(
        requestOptions: options,
        response: Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 403,
          data: <String, dynamic>{
            'statusCode': 403,
            'message': 'Development reward confirmation is disabled.',
          },
        ),
        type: DioExceptionType.badResponse,
      );
    });
    final RewardedAdsService service = RewardedAdsService(
      dio: dio,
      releaseModeOverride: false,
    );

    expect(
      await service.confirmRewardForTesting('session-1'),
      RewardedVerificationResult.rejected,
    );
  });

  test(
    'debug locally earned reward bypasses disabled production test endpoint',
    () {
      final Dio dio = mockDio((RequestOptions options) async {
        throw StateError('No request expected: ${options.path}');
      });
      final RewardedAdsService service = RewardedAdsService(
        dio: dio,
        releaseModeOverride: false,
      );

      expect(
        service.applyEarnedFallbackForTesting(
          RewardedVerificationResult.rejected,
          'session-1',
        ),
        RewardedVerificationResult.granted,
      );
    },
  );

  test('release build never accepts the local earned fallback', () {
    final Dio dio = mockDio((RequestOptions options) async {
      throw StateError('No request expected: ${options.path}');
    });
    final RewardedAdsService service = RewardedAdsService(
      dio: dio,
      releaseModeOverride: true,
    );

    expect(
      service.applyEarnedFallbackForTesting(
        RewardedVerificationResult.rejected,
        'session-1',
      ),
      RewardedVerificationResult.rejected,
    );
  });

  test(
    'release polling accepts a delayed SSV grant without another ad',
    () async {
      int polls = 0;
      late final Dio dio;
      dio = mockDio((RequestOptions options) async {
        if (options.path == '/rewarded-ads/config') {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: configuration(),
          );
        }
        polls += 1;
        return Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: <String, dynamic>{
            'status': polls >= 3 ? 'granted' : 'pending',
            'granted': polls >= 3,
          },
        );
      });
      final RewardedAdsService service = RewardedAdsService(
        dio: dio,
        releaseModeOverride: true,
        delay: (_) async {},
      );

      expect(
        await service.pollSessionForTesting('session-1', attempts: 3),
        RewardedVerificationResult.granted,
      );
      expect(polls, 3);
    },
  );

  test('release polling reports pending without granting access', () async {
    final Dio dio = mockDio((RequestOptions options) async {
      return Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: 200,
        data: <String, dynamic>{'status': 'pending', 'granted': false},
      );
    });
    final RewardedAdsService service = RewardedAdsService(
      dio: dio,
      releaseModeOverride: true,
      delay: (_) async {},
    );

    expect(
      await service.pollSessionForTesting('session-1', attempts: 2),
      RewardedVerificationResult.pending,
    );
  });

  test(
    'a new service instance rediscovers a durable video entitlement',
    () async {
      int sessionRequests = 0;
      final List<Map<String, dynamic>> requestBodies = <Map<String, dynamic>>[];
      final Dio dio = mockDio((RequestOptions options) async {
        if (options.path == '/rewarded-ads/config') {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: configuration(),
          );
        }
        if (options.path == '/rewarded-ads/sessions') {
          sessionRequests += 1;
          requestBodies.add(Map<String, dynamic>.from(options.data as Map));
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 201,
            data: <String, dynamic>{
              'required': false,
              'reason': 'entitlement',
              'granted': true,
              'entitlementGranted': true,
              'sessionId': 'session-1',
              'contextId': 'chapter-1',
              'gateStage': 'initial',
            },
          );
        }
        throw StateError('Unexpected request: ${options.path}');
      });

      for (int launch = 0; launch < 2; launch += 1) {
        final RewardedAdsService service = RewardedAdsService(
          dio: dio,
          releaseModeOverride: true,
        );
        expect(
          await service.gate(
            RewardedPlacement.freeVideo,
            contextId: 'chapter-1',
            gateStage: FreeVideoGateStage.initial,
            rewardDescription: 'video access',
          ),
          isTrue,
        );
      }

      expect(sessionRequests, 2);
      expect(
        requestBodies,
        everyElement(
          containsPair('gateStage', FreeVideoGateStage.initial.apiValue),
        ),
      );
      expect(
        requestBodies,
        everyElement(containsPair('contextId', 'chapter-1')),
      );
    },
  );

  test(
    'a restarted app resumes a pending session and accepts late SSV',
    () async {
      int polls = 0;
      final Dio dio = mockDio((RequestOptions options) async {
        if (options.path == '/rewarded-ads/config') {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: configuration(),
          );
        }
        if (options.path == '/rewarded-ads/sessions') {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 201,
            data: <String, dynamic>{
              'required': true,
              'sessionId': 'session-late',
              'ssvUserId': 'user-id',
              'resumed': true,
              'verificationPending': true,
              'contextId': 'chapter-1',
              'gateStage': 'progress_60',
            },
          );
        }
        if (options.path == '/rewarded-ads/sessions/session-late') {
          polls += 1;
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: <String, dynamic>{
              'status': polls >= 2 ? 'granted' : 'pending',
              'granted': polls >= 2,
            },
          );
        }
        throw StateError('Unexpected request: ${options.path}');
      });
      final RewardedAdsService restartedService = RewardedAdsService(
        dio: dio,
        releaseModeOverride: true,
        delay: (_) async {},
      );

      expect(
        await restartedService.gate(
          RewardedPlacement.freeVideo,
          contextId: 'chapter-1',
          gateStage: FreeVideoGateStage.progress60,
          rewardDescription: 'remaining video access',
        ),
        isTrue,
      );
      expect(polls, 2);
    },
  );

  test(
    'disabled ads bypass staged video gates without creating sessions',
    () async {
      int sessionRequests = 0;
      final Dio dio = mockDio((RequestOptions options) async {
        if (options.path == '/rewarded-ads/config') {
          return Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: configuration(adsEnabled: false),
          );
        }
        sessionRequests += 1;
        throw StateError('Unexpected request: ${options.path}');
      });
      final RewardedAdsService service = RewardedAdsService(dio: dio);

      expect(
        await service.gate(
          RewardedPlacement.freeVideo,
          contextId: 'chapter-1',
          gateStage: FreeVideoGateStage.initial,
          rewardDescription: 'video access',
        ),
        isTrue,
      );
      expect(sessionRequests, 0);
    },
  );

  test(
    'enabled app policy preserves an enabled backend advertising response',
    () async {
      final Dio dio = mockDio((RequestOptions options) async {
        return Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: configuration(),
        );
      });
      final RewardedAdsService service = RewardedAdsService(dio: dio);

      final RewardedAdsConfiguration? result = await service
          .refreshConfiguration();

      expect(result, isNotNull);
      expect(result!.adsEnabled, isTrue);
      expect(result.dailyChallengeRemaining, 3);
      expect(result.dailyChallengeXp, 10);
      expect(result.callFreeRemaining, 1);
      expect(result.callCreditsPerAd, 3);
      expect(result.cvCreditsPerAd, 1);
    },
  );
}
