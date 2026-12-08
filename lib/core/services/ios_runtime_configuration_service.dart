import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Response;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:screen_protector/screen_protector.dart';

import '../models/ios_runtime_configuration.dart';
import 'api_client.dart';

class IosRuntimeConfigurationService extends GetxService
    with WidgetsBindingObserver {
  IosRuntimeConfigurationService({required ApiClient apiClient})
    : _dio = apiClient.dio,
      _diagnosticSessionId = _createDiagnosticSessionId();

  static const IosRuntimeConfiguration _safeDefaults = IosRuntimeConfiguration(
    appAttachEnabled: false,
    blackScreenDiagnosticsEnabled: false,
    refreshAfter: Duration(minutes: 5),
  );
  static const int _maximumBufferedEvents = 40;
  static const int _maximumEventsPerMinute = 60;
  static const int _uploadBatchSize = 10;

  final Dio _dio;
  final String _diagnosticSessionId;
  final List<Map<String, dynamic>> _diagnosticBuffer = <Map<String, dynamic>>[];

  IosRuntimeConfiguration _configuration = _safeDefaults;
  IosRuntimeConfiguration? _pendingConfiguration;
  DateTime? _lastRefreshAt;
  Future<void>? _refreshFuture;
  Future<void>? _uploadFuture;
  Timer? _flushTimer;
  DateTime _rateLimitWindowStartedAt = DateTime.now();
  int _eventsInRateLimitWindow = 0;
  int _diagnosticSequence = 0;
  int _unsafeTransitionDepth = 0;
  String? _buildNumber;

  bool get appAttachEnabled => _configuration.appAttachEnabled;
  bool get diagnosticsEnabled => _configuration.blackScreenDiagnosticsEnabled;

  @override
  void onInit() {
    super.onInit();
    if (!Platform.isIOS) return;
    WidgetsBinding.instance.addObserver(this);
    ScreenProtector.setDiagnosticEventListener(_handleNativeDiagnosticEvent);
  }

  Future<void> refreshIfStale({bool force = false}) {
    if (!Platform.isIOS) return Future<void>.value();
    final DateTime? refreshedAt = _lastRefreshAt;
    if (!force &&
        refreshedAt != null &&
        DateTime.now().difference(refreshedAt) < _configuration.refreshAfter) {
      return Future<void>.value();
    }
    final Future<void>? activeRefresh = _refreshFuture;
    if (activeRefresh != null) return activeRefresh;

    final Future<void> refresh = _refresh();
    _refreshFuture = refresh;
    return refresh.whenComplete(() {
      if (identical(_refreshFuture, refresh)) {
        _refreshFuture = null;
      }
    });
  }

  void beginUnsafeRenderingTransition() {
    if (!Platform.isIOS) return;
    _unsafeTransitionDepth += 1;
  }

  void endUnsafeRenderingTransition() {
    if (!Platform.isIOS || _unsafeTransitionDepth <= 0) return;
    _unsafeTransitionDepth -= 1;
    if (_unsafeTransitionDepth == 0 && _pendingConfiguration != null) {
      final IosRuntimeConfiguration pending = _pendingConfiguration!;
      _pendingConfiguration = null;
      unawaited(_applyConfiguration(pending));
    }
  }

  Future<bool> suspendScreenshotProtectionForNativeOverlay() async {
    if (!Platform.isIOS) return true;
    recordDiagnostic(
      'screen_protection',
      'native_overlay_suspension_requested',
      'started',
    );
    try {
      final bool suspended =
          await ScreenProtector.suspendIosScreenshotProtection();
      recordDiagnostic(
        'screen_protection',
        'native_overlay_suspension_completed',
        suspended ? 'success' : 'failure',
      );
      return suspended;
    } catch (error) {
      recordDiagnostic(
        'screen_protection',
        'native_overlay_suspension_failed',
        'failure',
        attributes: <String, Object?>{
          'error_type': error.runtimeType.toString(),
        },
      );
      return false;
    }
  }

  Future<void> resumeScreenshotProtectionAfterNativeOverlay() async {
    if (!Platform.isIOS) return;
    // Let the native full-screen controller finish removing its window before
    // ScreenProtectorKit reconnects the secure view hierarchy.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    try {
      final bool resumed =
          await ScreenProtector.resumeIosScreenshotProtection();
      recordDiagnostic(
        'screen_protection',
        'native_overlay_protection_restored',
        resumed ? 'success' : 'failure',
      );
      recordRenderingSnapshots('native_overlay_protection_restored');
    } catch (error) {
      recordDiagnostic(
        'screen_protection',
        'native_overlay_protection_restore_failed',
        'failure',
        attributes: <String, Object?>{
          'error_type': error.runtimeType.toString(),
        },
      );
    }
  }

  void recordDiagnostic(
    String source,
    String event,
    String status, {
    Map<String, Object?> attributes = const <String, Object?>{},
  }) {
    if (!Platform.isIOS) return;
    if (kDebugMode) {
      debugPrint(
        '[IOS_BLACK_SCREEN][$source] event=$event status=$status '
        'attributes=$attributes',
      );
    }
    if (!diagnosticsEnabled) return;
    final DateTime now = DateTime.now();
    if (now.difference(_rateLimitWindowStartedAt) >=
        const Duration(minutes: 1)) {
      _rateLimitWindowStartedAt = now;
      _eventsInRateLimitWindow = 0;
    }
    if (_eventsInRateLimitWindow >= _maximumEventsPerMinute) return;
    _eventsInRateLimitWindow += 1;
    _diagnosticSequence += 1;

    _diagnosticBuffer.add(<String, dynamic>{
      'sequence': _diagnosticSequence,
      'occurredAt': now.toUtc().toIso8601String(),
      'source': _safeText(source, 40),
      'event': _safeText(event, 80),
      'status': _safeText(status, 24),
      'attributes': _sanitizeAttributes(attributes),
    });
    if (_diagnosticBuffer.length > _maximumBufferedEvents) {
      _diagnosticBuffer.removeAt(0);
    }

    if (_diagnosticBuffer.length >= _uploadBatchSize) {
      unawaited(_flushDiagnostics());
    } else {
      _flushTimer ??= Timer(const Duration(seconds: 5), () {
        _flushTimer = null;
        unawaited(_flushDiagnostics());
      });
    }
  }

  void recordFlutterFrame(
    String event, {
    Map<String, Object?> attributes = const <String, Object?>{},
  }) {
    if (!Platform.isIOS || (!diagnosticsEnabled && !kDebugMode)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      recordDiagnostic(
        'flutter_rendering',
        event,
        'frame_presented',
        attributes: attributes,
      );
    });
  }

  void recordRenderingSnapshots(String trigger) {
    if (!Platform.isIOS || (!diagnosticsEnabled && !kDebugMode)) return;

    void capture(String suffix) {
      unawaited(
        ScreenProtector.captureIosRenderingSnapshot(
          '${trigger}_$suffix',
        ).catchError((Object error) {
          recordDiagnostic(
            'flutter_rendering',
            'rendering_snapshot_failed',
            'failure',
            attributes: <String, Object?>{
              'trigger': '${trigger}_$suffix',
              'error_type': error.runtimeType.toString(),
            },
          );
        }),
      );
    }

    capture('immediate');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      capture('after_flutter_frame');
    });
    Timer(const Duration(milliseconds: 250), () => capture('after_250ms'));
    Timer(const Duration(seconds: 1), () => capture('after_1s'));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    recordDiagnostic(
      'flutter_lifecycle',
      'application_lifecycle_changed',
      'observed',
      attributes: <String, Object?>{'state': state.name},
    );
  }

  Future<void> _refresh() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 3),
      );
      final String build = packageInfo.buildNumber.trim();
      if (!RegExp(r'^\d{1,10}$').hasMatch(build)) return;
      _buildNumber = build;

      final Response<Map<String, dynamic>> response = await _dio
          .get<Map<String, dynamic>>(
            '/client-runtime/config',
            queryParameters: <String, String>{
              'platform': 'ios',
              'build': build,
            },
            options: Options(
              headers: const <String, String>{
                'X-Ios-Runtime-Config-Capability': 'v1',
              },
            ),
          )
          .timeout(const Duration(seconds: 5));
      final Map<String, dynamic>? data = response.data;
      if (data == null) return;
      final IosRuntimeConfiguration next = IosRuntimeConfiguration.fromJson(
        data,
      );
      _lastRefreshAt = DateTime.now();
      if (_unsafeTransitionDepth > 0) {
        _pendingConfiguration = next;
        return;
      }
      await _applyConfiguration(next);
    } catch (_) {
      // A runtime-config outage must never alter the current safe state or
      // interrupt normal application behavior.
    }
  }

  Future<void> _applyConfiguration(IosRuntimeConfiguration next) async {
    final bool wasDiagnosticsEnabled = diagnosticsEnabled;
    _configuration = next;
    if (!next.blackScreenDiagnosticsEnabled) {
      _flushTimer?.cancel();
      _flushTimer = null;
      _diagnosticBuffer.clear();
    }

    try {
      await ScreenProtector.configureIosRuntime(
        appAttachEnabled: next.appAttachEnabled,
        // Local debug runs must always receive native window/view diagnostics;
        // the backend flag controls only persisted remote diagnostics.
        diagnosticsEnabled: next.blackScreenDiagnosticsEnabled || kDebugMode,
        diagnosticSessionId: _diagnosticSessionId,
      );
    } catch (_) {
      // Screen protection retains its native scene-scoped default if the
      // method channel is temporarily unavailable.
    }

    if (!wasDiagnosticsEnabled && next.blackScreenDiagnosticsEnabled) {
      recordDiagnostic(
        'flutter_runtime_config',
        'diagnostics_enabled',
        'success',
        attributes: <String, Object?>{
          'app_attach_enabled': next.appAttachEnabled,
        },
      );
      recordFlutterFrame('diagnostics_first_flutter_frame');
    }
  }

  void _handleNativeDiagnosticEvent(Map<String, dynamic> event) {
    final dynamic attributes = event['attributes'];
    recordDiagnostic(
      event['source']?.toString() ?? 'native_ios',
      event['event']?.toString() ?? 'unknown_native_event',
      event['status']?.toString() ?? 'observed',
      attributes: attributes is Map
          ? Map<String, Object?>.from(attributes)
          : const <String, Object?>{},
    );
  }

  Future<void> _flushDiagnostics() {
    if (!diagnosticsEnabled || _diagnosticBuffer.isEmpty) {
      return Future<void>.value();
    }
    final Future<void>? activeUpload = _uploadFuture;
    if (activeUpload != null) return activeUpload;

    final Future<void> upload = _uploadDiagnosticBatch();
    _uploadFuture = upload;
    return upload.whenComplete(() {
      if (identical(_uploadFuture, upload)) _uploadFuture = null;
      if (diagnosticsEnabled && _diagnosticBuffer.isNotEmpty) {
        _flushTimer ??= Timer(const Duration(seconds: 5), () {
          _flushTimer = null;
          unawaited(_flushDiagnostics());
        });
      }
    });
  }

  Future<void> _uploadDiagnosticBatch() async {
    final String? build = _buildNumber;
    if (build == null || _diagnosticBuffer.isEmpty) return;
    final int count = min(_uploadBatchSize, _diagnosticBuffer.length);
    final List<Map<String, dynamic>> batch = _diagnosticBuffer
        .take(count)
        .map(Map<String, dynamic>.from)
        .toList(growable: false);
    _diagnosticBuffer.removeRange(0, count);
    try {
      await _dio
          .post<Map<String, dynamic>>(
            '/client-runtime/diagnostics',
            data: <String, dynamic>{
              'sessionId': _diagnosticSessionId,
              'build': build,
              'events': batch,
            },
            options: Options(
              headers: const <String, String>{
                'X-Ios-Runtime-Config-Capability': 'v1',
              },
            ),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Diagnostic delivery is best-effort and must not retain an unbounded
      // retry queue or affect application functionality.
    }
  }

  Map<String, Object?> _sanitizeAttributes(Map<String, Object?> attributes) {
    final Map<String, Object?> sanitized = <String, Object?>{};
    final RegExp safeKey = RegExp(r'^[A-Za-z0-9_]{1,40}$');
    final RegExp blockedKey = RegExp(
      r'(auth|cookie|email|header|password|phone|secret|token|url)',
      caseSensitive: false,
    );
    for (final MapEntry<String, Object?> entry in attributes.entries.take(12)) {
      if (!safeKey.hasMatch(entry.key) || blockedKey.hasMatch(entry.key)) {
        continue;
      }
      final Object? value = entry.value;
      if (value is String) {
        sanitized[entry.key] = _safeText(value, 160);
      } else if (value is num || value is bool || value == null) {
        sanitized[entry.key] = value;
      }
    }
    return sanitized;
  }

  String _safeText(String value, int maximumLength) {
    final String singleLine = value.replaceAll(RegExp(r'[\r\n\t]'), ' ');
    return singleLine.length <= maximumLength
        ? singleLine
        : singleLine.substring(0, maximumLength);
  }

  static String _createDiagnosticSessionId() {
    final Random random = Random.secure();
    final String randomPart = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((int value) => value.toRadixString(16).padLeft(2, '0')).join();
    return '${DateTime.now().microsecondsSinceEpoch}_$randomPart';
  }

  @override
  void onClose() {
    if (Platform.isIOS) {
      WidgetsBinding.instance.removeObserver(this);
      ScreenProtector.setDiagnosticEventListener(null);
    }
    _flushTimer?.cancel();
    _diagnosticBuffer.clear();
    super.onClose();
  }
}
