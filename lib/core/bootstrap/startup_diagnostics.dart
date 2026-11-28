import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Privacy-safe startup telemetry. Stage names are fixed by the application;
/// errors and durations never include credentials, tokens, or user payloads.
class StartupDiagnostics {
  StartupDiagnostics._();

  static final Stopwatch _startupStopwatch = Stopwatch()..start();

  static Future<T> trace<T>(
    String stage,
    Future<T> Function() operation, {
    Duration? timeout,
  }) async {
    final Stopwatch stopwatch = Stopwatch()..start();
    await breadcrumb('${stage}_start');

    try {
      final Future<T> future = operation();
      final T result = timeout == null
          ? await future
          : await future.timeout(timeout);
      await _finish(stage, stopwatch.elapsed, 'success');
      return result;
    } on TimeoutException catch (error, stackTrace) {
      await _finish(stage, stopwatch.elapsed, 'timeout');
      await recordFailure(stage, error, stackTrace);
      rethrow;
    } catch (error, stackTrace) {
      await _finish(stage, stopwatch.elapsed, 'failure');
      await recordFailure(stage, error, stackTrace);
      rethrow;
    }
  }

  static Future<void> breadcrumb(String stage) async {
    try {
      if (Firebase.apps.isEmpty) return;
      await FirebaseCrashlytics.instance.setCustomKey(
        'startup_last_stage',
        stage,
      );
      await FirebaseCrashlytics.instance.setCustomKey(
        'startup_elapsed_ms',
        _startupStopwatch.elapsedMilliseconds,
      );
      FirebaseCrashlytics.instance.log('startup:$stage');
    } catch (_) {
      // Diagnostics must never become a startup dependency.
    }
  }

  static Future<void> recordFailure(
    String stage,
    Object error,
    StackTrace stackTrace,
  ) async {
    try {
      if (Firebase.apps.isEmpty) return;
      await FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'Startup stage failed: $stage',
        fatal: false,
      );
    } catch (_) {
      // Diagnostics must never become a startup dependency.
    }
  }

  static Future<void> _finish(
    String stage,
    Duration duration,
    String result,
  ) async {
    try {
      if (Firebase.apps.isEmpty) return;
      await FirebaseCrashlytics.instance.setCustomKey(
        'startup_${stage}_ms',
        duration.inMilliseconds,
      );
      await breadcrumb('${stage}_$result');
    } catch (_) {
      // Diagnostics must never become a startup dependency.
    }
  }
}
