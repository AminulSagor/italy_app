import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../../../core/controllers/adaptive_network_video_controller.dart';
import '../../../../../core/controllers/hls_playback_recovery_coordinator.dart';
import '../../../../../core/controllers/video_playback_wakelock.dart';
import '../../../../../core/themes/app_colors.dart';
import '../../../../../core/themes/app_font.dart';
import '../models/chapter_detail_models.dart';
import 'chapter_video_fullscreen_view.dart';
import 'chapter_video_player_surface.dart';
import '../../../../../core/models/rewarded_ads_models.dart';
import '../../../../../core/services/ios_runtime_configuration_service.dart';
import '../../../../../core/services/rewarded_ads/rewarded_ads_service.dart';

class ChapterVideoCard extends StatefulWidget {
  final ChapterDetailModel detail;
  final int playbackCommand;
  final bool shouldPlay;
  final Future<ChapterVideoAccessModel?> Function({bool forceRefresh})
  loadVideoAccess;
  final ValueChanged<bool> onPlaybackChanged;
  final void Function(Duration position, Duration duration) onProgressChanged;
  final bool isFreeLesson;

  const ChapterVideoCard({
    super.key,
    required this.detail,
    required this.playbackCommand,
    required this.shouldPlay,
    required this.loadVideoAccess,
    required this.onPlaybackChanged,
    required this.onProgressChanged,
    required this.isFreeLesson,
  });

  @override
  State<ChapterVideoCard> createState() => _ChapterVideoCardState();
}

class _ChapterVideoCardState extends State<ChapterVideoCard>
    with WidgetsBindingObserver {
  static const int _rewardedAdThresholdPercent = 60;

  VideoPlayerController? _videoController;
  final VideoPlaybackWakelock _playbackWakelock = VideoPlaybackWakelock();
  Future<void>? _initializationFuture;
  late final ValueNotifier<bool> _hasWatchedFullyNotifier;
  final ValueNotifier<VideoPlayerController?> _controllerNotifier =
      ValueNotifier<VideoPlayerController?>(null);
  final ValueNotifier<String> _selectedQualityNotifier = ValueNotifier<String>(
    'Auto',
  );
  final ValueNotifier<String?> _recoveryMessageNotifier =
      ValueNotifier<String?>(null);
  late final HlsPlaybackRecoveryCoordinator _recoveryCoordinator;

  ChapterVideoAccessModel? _videoAccess;
  bool _initialRewardGatePassed = false;
  bool _thresholdRewardGatePassed = false;
  Future<bool>? _rewardGateFuture;

  /// iOS: a full-screen rewarded ad plays its own video on top of the lesson.
  /// After it closes, the existing player keeps playing audio but stops
  /// rendering frames (black picture), so it is rebuilt before resuming.
  bool _rebuildPlayerAfterAd = false;
  bool _isInitializing = false;
  bool _isChangingQuality = false;
  String? _errorMessage;
  int _lastPlaybackCommand = 0;
  bool _lastReportedPlaying = false;
  bool _playbackIntent = false;
  int _lastReportedPercent = 0;
  int _currentVideoPercent = 0;
  String? _lastDiagnosticPlaybackState;

  IosRuntimeConfigurationService? get _diagnostics =>
      Get.isRegistered<IosRuntimeConfigurationService>()
      ? Get.find<IosRuntimeConfigurationService>()
      : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recoveryCoordinator = HlsPlaybackRecoveryCoordinator(
      onRecover: _recoverPlayback,
      onRecoveryExhausted: _handleRecoveryExhausted,
    );
    _lastPlaybackCommand = widget.playbackCommand;
    _lastReportedPercent = widget.detail.progress.videoWatchPercent;
    _currentVideoPercent = _lastReportedPercent;
    _hasWatchedFullyNotifier = ValueNotifier<bool>(
      widget.detail.progress.videoWatchPercent >= 100,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _ensurePlayerInitialized();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ChapterVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.detail.id != widget.detail.id) {
      _lastReportedPercent = widget.detail.progress.videoWatchPercent;
      _currentVideoPercent = _lastReportedPercent;
      _initialRewardGatePassed = false;
      _thresholdRewardGatePassed = false;
      _rewardGateFuture = null;
      _hasWatchedFullyNotifier.value =
          widget.detail.progress.videoWatchPercent >= 100;
      _disposePlayer();
      _videoAccess = null;
      _selectedQualityNotifier.value = 'Auto';
      _initializationFuture = null;
      _isInitializing = false;
      _isChangingQuality = false;
      _playbackIntent = false;
      _errorMessage = null;
      _recoveryMessageNotifier.value = null;
      _recoveryCoordinator.reset();
    }

    final int savedPercent = widget.detail.progress.videoWatchPercent;
    if (savedPercent > _lastReportedPercent) {
      _lastReportedPercent = savedPercent;
    }
    if (savedPercent > _currentVideoPercent) {
      _currentVideoPercent = savedPercent;
    }
    if (savedPercent >= 100 && !_hasWatchedFullyNotifier.value) {
      _hasWatchedFullyNotifier.value = true;
    }

    if (widget.playbackCommand != _lastPlaybackCommand) {
      _lastPlaybackCommand = widget.playbackCommand;
      if (widget.shouldPlay) {
        _play();
      } else {
        _pause();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recoveryCoordinator.dispose();
    _playbackWakelock.dispose();
    _disposePlayer();
    _controllerNotifier.dispose();
    _selectedQualityNotifier.dispose();
    _recoveryMessageNotifier.dispose();
    _hasWatchedFullyNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _diagnostics?.recordDiagnostic(
      'video_player',
      'video_app_lifecycle_changed',
      'observed',
      attributes: <String, Object?>{'state': state.name},
    );
    if (state == AppLifecycleState.resumed) {
      _recoveryCoordinator.handleAppResumed();
    }
  }

  Future<void> _ensurePlayerInitialized() async {
    final VideoPlayerController? currentController = _videoController;
    if (currentController?.value.isInitialized == true) {
      return;
    }

    final Future<void>? activeInitialization = _initializationFuture;
    if (activeInitialization != null) {
      await activeInitialization;
      return;
    }

    final Future<void> initialization = _initializePlayer();
    _initializationFuture = initialization;

    try {
      await initialization;
    } finally {
      _initializationFuture = null;
    }
  }

  Future<void> _initializePlayer() async {
    _diagnostics?.recordDiagnostic(
      'video_player',
      'video_initialization',
      'started',
    );
    if (mounted) {
      setState(() {
        _isInitializing = true;
        _errorMessage = null;
      });
    }

    ChapterVideoAccessModel? access;
    VideoPlayerController? controller;

    try {
      access = await widget.loadVideoAccess(forceRefresh: false);

      if (access == null || !access.canPlay) {
        throw StateError(_videoAccessMessage(access));
      }

      _videoAccess = access;
      _selectedQualityNotifier.value = 'Auto';

      controller = _createVideoController(
        streamUrl: access.streamUrl,
        access: access,
      );

      await controller.initialize();
      await _seekToSavedProgress(controller);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _videoController = controller;
      _controllerNotifier.value = controller;
      controller.addListener(_onVideoTick);
      _playbackWakelock.attach(controller);
      _recoveryCoordinator.updateAccess(
        expiresAt: access.expiresAt,
        requiresSignedAccess: access.requiresSignedCookies,
      );

      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_initialization',
        'success',
        attributes: <String, Object?>{
          'duration_ms': controller.value.duration.inMilliseconds,
        },
      );
      _diagnostics?.recordFlutterFrame('video_surface_initialized');

      setState(() {
        _isInitializing = false;
        _errorMessage = null;
        _recoveryMessageNotifier.value = null;
      });
    } catch (error) {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_initialization',
        'failure',
        attributes: <String, Object?>{
          'error_type': error.runtimeType.toString(),
        },
      );
      await controller?.dispose();

      if (!mounted) {
        return;
      }

      setState(() {
        _isInitializing = false;
        _errorMessage = _videoAccessMessage(access);
      });
    }
  }

  VideoPlayerController _createVideoController({
    required String streamUrl,
    required ChapterVideoAccessModel access,
  }) {
    final Uri streamUri = Uri.parse(streamUrl);

    if (!streamUri.hasScheme || streamUri.host.isEmpty) {
      throw StateError('Invalid HLS stream URL.');
    }

    return createAdaptiveNetworkVideoController(
      uri: streamUri,
      forceHls: true,
      httpHeaders: access.videoHttpHeaders,
    );
  }

  String _videoAccessMessage(ChapterVideoAccessModel? access) {
    switch (access?.status) {
      case ChapterVideoTranscodeStatus.pending:
        return 'Video processing has not started yet. Tap to check again.';

      case ChapterVideoTranscodeStatus.processing:
        return 'Video is still processing. Tap to check again.';

      case ChapterVideoTranscodeStatus.failed:
        return access?.retryable == true
            ? 'Video processing failed. Tap to retry.'
            : 'Video processing failed.';

      case ChapterVideoTranscodeStatus.notRequired:
        return 'This video has not been converted to HLS yet.';

      case ChapterVideoTranscodeStatus.ready:
        if (access == null || access.streamUrl.isEmpty) {
          return 'The HLS stream URL is unavailable. Tap to retry.';
        }

        if (access.requiresSignedCookies && !access.hasCloudFrontCookies) {
          return 'CloudFront video access could not be prepared. Tap to retry.';
        }

        return 'Video could not be loaded. Tap to retry.';

      case ChapterVideoTranscodeStatus.unknown:
      case null:
        return 'video_could_not_be_loaded_tap_to_retry'.tr;
    }
  }

  Future<void> _seekToSavedProgress(VideoPlayerController controller) async {
    final Duration duration = controller.value.duration;
    final double savedProgress = widget.detail.videoProgress
        .clamp(0.0, 1.0)
        .toDouble();

    if (duration.inMilliseconds <= 0 || savedProgress <= 0) {
      return;
    }

    if (savedProgress >= 1) {
      await controller.seekTo(Duration.zero);
      return;
    }

    await controller.seekTo(
      Duration(milliseconds: (duration.inMilliseconds * savedProgress).round()),
    );
  }

  void _disposePlayer() {
    final VideoPlayerController? controller = _videoController;
    if (controller == null) return;

    _playbackWakelock.detach();
    _controllerNotifier.value = null;
    controller.removeListener(_onVideoTick);
    controller.dispose();
    _videoController = null;
  }

  void _onVideoTick() {
    final VideoPlayerController? controller = _videoController;
    if (controller == null) {
      return;
    }

    _recoveryCoordinator.updatePlaybackValue(controller.value);

    final VideoPlayerValue diagnosticValue = controller.value;
    final String diagnosticState = <String>[
      diagnosticValue.isInitialized ? 'initialized' : 'uninitialized',
      diagnosticValue.isPlaying ? 'playing' : 'not_playing',
      diagnosticValue.isBuffering ? 'buffering' : 'not_buffering',
      diagnosticValue.hasError ? 'error' : 'no_error',
    ].join(':');
    if (_lastDiagnosticPlaybackState != diagnosticState) {
      _lastDiagnosticPlaybackState = diagnosticState;
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_playback_state_changed',
        diagnosticValue.hasError ? 'failure' : 'observed',
        attributes: <String, Object?>{
          'initialized': diagnosticValue.isInitialized,
          'playing': diagnosticValue.isPlaying,
          'buffering': diagnosticValue.isBuffering,
          'has_error': diagnosticValue.hasError,
          'position_ms': diagnosticValue.position.inMilliseconds,
        },
      );
    }

    if (!controller.value.isInitialized || controller.value.hasError) {
      return;
    }

    _reportPlaybackState(controller.value.isPlaying);

    final Duration duration = controller.value.duration;
    final Duration position = controller.value.position;
    if (duration.inMilliseconds <= 0) {
      return;
    }

    final Duration remaining = duration - position;
    final bool isComplete =
        position > Duration.zero &&
        (position >= duration ||
            remaining <= const Duration(milliseconds: 150));
    final int percent = isComplete
        ? 100
        : ((position.inMilliseconds / duration.inMilliseconds) * 100)
              .floor()
              .clamp(0, 99)
              .toInt();
    _currentVideoPercent = percent;
    final bool reachedRewardedAdThreshold =
        widget.isFreeLesson &&
        !_thresholdRewardGatePassed &&
        _lastReportedPercent < _rewardedAdThresholdPercent &&
        percent >= _rewardedAdThresholdPercent;

    if (isComplete && !_hasWatchedFullyNotifier.value) {
      _hasWatchedFullyNotifier.value = true;
    }
    if (isComplete) {
      _playbackIntent = false;
    }

    if (reachedRewardedAdThreshold) {
      unawaited(_pauseForRewardedAdUnlock());
    }

    if (percent == 100 && _lastReportedPercent < 100) {
      _lastReportedPercent = 100;
      widget.onProgressChanged(duration, duration);
      return;
    }

    final bool reachedQuizThreshold =
        _lastReportedPercent < 80 && percent >= 80;
    if (reachedQuizThreshold || percent >= _lastReportedPercent + 5) {
      _lastReportedPercent = percent;
      widget.onProgressChanged(position, duration);
    }
  }

  void _reportPlaybackState(bool isPlaying) {
    if (_lastReportedPlaying == isPlaying) return;
    _lastReportedPlaying = isPlaying;
    widget.onPlaybackChanged(isPlaying);
  }

  Future<void> _pause() async {
    final VideoPlayerController? controller = _videoController;
    if (controller == null || !controller.value.isInitialized) return;
    await controller.pause();
    _playbackIntent = false;
    _reportPlaybackState(false);
  }

  Future<void> _play() async {
    if (!await _ensureRewardGatePassed()) return;
    if (_rebuildPlayerAfterAd) {
      _rebuildPlayerAfterAd = false;
      await _rebuildPlayerAfterFullScreenAd();
    }
    if (_videoController != null &&
        _videoController?.value.isInitialized != true &&
        _videoAccess != null) {
      await _retryPlayback();
    } else {
      await _ensurePlayerInitialized();
    }

    if (_videoAccess?.isExpiredOrNearExpiry == true) {
      await _recoveryCoordinator.recoverNow(refreshAccess: true);
    }

    final VideoPlayerController? controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final VideoPlayerValue value = controller.value;
    if (value.duration.inMilliseconds > 0 &&
        value.position >= value.duration - const Duration(milliseconds: 400)) {
      await controller.seekTo(Duration.zero);
    }

    await controller.play();
    _playbackIntent = true;
    _reportPlaybackState(true);
  }

  Future<bool> _ensureRewardGatePassed() async {
    if (!widget.isFreeLesson) {
      return true;
    }

    if (!_initialRewardGatePassed) {
      final bool initialAllowed = await _requestRewardedAdGate(
        isThresholdGate: false,
      );
      if (!initialAllowed) return false;
    }

    if (_currentVideoPercent < _rewardedAdThresholdPercent ||
        _thresholdRewardGatePassed) {
      return true;
    }

    return _requestRewardedAdGate(isThresholdGate: true);
  }

  Future<bool> _requestRewardedAdGate({required bool isThresholdGate}) {
    return _rewardGateFuture ??=
        _requestRewardedAdUnlock(isThresholdGate: isThresholdGate).whenComplete(
          () {
            _rewardGateFuture = null;
          },
        );
  }

  Future<void> _pauseForRewardedAdUnlock() async {
    final RewardedAdsConfiguration? currentConfiguration =
        Get.find<RewardedAdsService>().configuration.value;
    if (currentConfiguration != null &&
        (!currentConfiguration.adsEnabled || currentConfiguration.isAdFree)) {
      _thresholdRewardGatePassed = true;
      return;
    }

    await _pause();
    if (!mounted) return;
    final bool allowed = await _ensureRewardGatePassed();
    if (!allowed || !mounted) return;
    await _play();
  }

  Future<bool> _requestRewardedAdUnlock({required bool isThresholdGate}) async {
    final RewardedAdsService rewardedAds = Get.find<RewardedAdsService>();
    final RewardedAdsConfiguration? configuration = await rewardedAds
        .refreshConfiguration();
    if (configuration == null ||
        !configuration.adsEnabled ||
        configuration.isAdFree) {
      _markRewardGatePassed(isThresholdGate: isThresholdGate);
      return true;
    }
    if (!mounted) return false;

    try {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'rewarded_unlock_requested',
        'started',
        attributes: <String, Object?>{
          'threshold_gate': isThresholdGate,
        },
      );
      final bool allowed = await rewardedAds.gate(
        RewardedPlacement.freeVideo,
        contextId: widget.detail.id,
        gateStage: isThresholdGate
            ? FreeVideoGateStage.progress60
            : FreeVideoGateStage.initial,
        rewardDescription:
            (isThresholdGate
                    ? 'rewarded_reward_free_video_remaining'
                    : 'rewarded_reward_free_video_first')
                .tr,
      );
      if (allowed) {
        _markRewardGatePassed(isThresholdGate: isThresholdGate);
        if (Platform.isIOS) _rebuildPlayerAfterAd = true;
      }
      _diagnostics?.recordDiagnostic(
        'video_player',
        'rewarded_unlock_completed',
        allowed ? 'success' : 'failure',
        attributes: <String, Object?>{
          'threshold_gate': isThresholdGate,
        },
      );
      return allowed;
    } catch (error) {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'rewarded_unlock_completed',
        'failure',
        attributes: <String, Object?>{
          'error_type': error.runtimeType.toString(),
        },
      );
      return false;
    }
  }

  /// Replaces the player with a fresh one at the same position and quality.
  /// On failure the existing player is kept.
  Future<void> _rebuildPlayerAfterFullScreenAd() async {
    final VideoPlayerController? controller = _videoController;
    if (!mounted ||
        controller == null ||
        !controller.value.isInitialized ||
        _videoAccess == null) {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'post_ad_player_rebuild',
        'skipped',
      );
      return;
    }
    _diagnostics?.recordDiagnostic(
      'video_player',
      'post_ad_player_rebuild',
      'started',
    );
    final bool rebuilt = await _recoveryCoordinator.runExclusive(() async {
      ChapterVideoAccessModel? access = _videoAccess;
      if (access?.isExpiredOrNearExpiry == true) {
        access = await widget.loadVideoAccess(forceRefresh: true);
      }
      if (!mounted || access == null || !access.canPlay) {
        return false;
      }
      return _replaceController(
        access: access,
        qualityLabel: _selectedQualityNotifier.value,
      );
    });
    _diagnostics?.recordDiagnostic(
      'video_player',
      'post_ad_player_rebuild',
      rebuilt ? 'success' : 'failure',
    );
    if (rebuilt) {
      _diagnostics?.recordFlutterFrame(
        'post_ad_video_surface_rebuilt',
        attributes: <String, Object?>{
          'initialized': _videoController?.value.isInitialized ?? false,
          'playing': _videoController?.value.isPlaying ?? false,
        },
      );
    }
  }

  void _markRewardGatePassed({required bool isThresholdGate}) {
    if (isThresholdGate) {
      _thresholdRewardGatePassed = true;
    } else {
      _initialRewardGatePassed = true;
    }
  }

  Future<void> _changeQuality(ChapterVideoQualityOption? quality) async {
    if (_isChangingQuality) {
      return;
    }

    if (_videoAccess == null || _videoController?.value.isInitialized != true) {
      return;
    }

    final String oldLabel = _selectedQualityNotifier.value;
    final String nextLabel = quality?.label ?? 'Auto';
    if (nextLabel == oldLabel) {
      return;
    }

    _isChangingQuality = true;
    try {
      final bool changed = await _recoveryCoordinator.runExclusive(() async {
        ChapterVideoAccessModel? access = _videoAccess;
        if (access?.isExpiredOrNearExpiry == true) {
          access = await widget.loadVideoAccess(forceRefresh: true);
        }
        if (access == null || !access.canPlay) {
          return false;
        }
        return _replaceController(access: access, qualityLabel: nextLabel);
      });
      if (!changed) {
        _showQualityChangeError();
      }
    } finally {
      _isChangingQuality = false;
    }
  }

  Future<bool> _recoverPlayback({
    required HlsPlaybackRecoveryReason reason,
    required bool refreshAccess,
  }) async {
    final ChapterVideoAccessModel? currentAccess = _videoAccess;
    if (!mounted || currentAccess == null) {
      return false;
    }

    ChapterVideoAccessModel? access = currentAccess;
    if (refreshAccess) {
      access = await widget.loadVideoAccess(forceRefresh: true);
    }
    if (!mounted || access == null || !access.canPlay) {
      return false;
    }

    return _replaceController(
      access: access,
      qualityLabel: _selectedQualityNotifier.value,
    );
  }

  Future<bool> _replaceController({
    required ChapterVideoAccessModel access,
    required String qualityLabel,
  }) async {
    _diagnostics?.recordDiagnostic(
      'video_player',
      'video_controller_replacement',
      'started',
    );
    final VideoPlayerController? oldController = _videoController;
    if (oldController == null) {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_controller_replacement',
        'failure',
        attributes: const <String, Object?>{'reason': 'missing_controller'},
      );
      return false;
    }
    final ChapterVideoAccessModel? oldAccess = _videoAccess;
    final String oldSelectedLabel = _selectedQualityNotifier.value;

    final ChapterVideoQualityOption? selectedQuality = _qualityForLabel(
      access,
      qualityLabel,
    );
    final String resolvedLabel = selectedQuality?.label ?? 'Auto';
    final String streamUrl = selectedQuality?.streamUrl ?? access.streamUrl;
    if (streamUrl.trim().isEmpty) {
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_controller_replacement',
        'failure',
        attributes: const <String, Object?>{'reason': 'missing_stream'},
      );
      return false;
    }

    final VideoPlayerValue oldValue = oldController.value;
    final Duration oldPosition = oldValue.position;
    final bool shouldResume = _playbackIntent;
    final double playbackSpeed = oldValue.playbackSpeed;
    VideoPlayerController? pendingController;

    try {
      pendingController = _createVideoController(
        streamUrl: streamUrl,
        access: access,
      );
      await pendingController.initialize();

      final Duration newDuration = pendingController.value.duration;
      final Duration targetPosition =
          newDuration.inMilliseconds > 0 && oldPosition > newDuration
          ? newDuration
          : oldPosition;
      if (targetPosition > Duration.zero) {
        await pendingController.seekTo(targetPosition);
      }
      await pendingController.setPlaybackSpeed(playbackSpeed);
    } catch (error) {
      await pendingController?.dispose();
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_controller_replacement',
        'failure',
        attributes: <String, Object?>{
          'reason': 'initialization_failed',
          'error_type': error.runtimeType.toString(),
        },
      );
      return false;
    }

    final VideoPlayerController newController = pendingController;
    if (!mounted || !identical(_videoController, oldController)) {
      await newController.dispose();
      _diagnostics?.recordDiagnostic(
        'video_player',
        'video_controller_replacement',
        'skipped',
        attributes: const <String, Object?>{'reason': 'stale_controller'},
      );
      return false;
    }

    if (oldController.value.isPlaying) {
      try {
        await oldController.pause();
      } catch (_) {
        // The replacement is already ready, so a stale-player pause failure
        // does not prevent the swap.
      }
    }

    if (!mounted || !identical(_videoController, oldController)) {
      await newController.dispose();
      return false;
    }

    try {
      oldController.removeListener(_onVideoTick);
      newController.addListener(_onVideoTick);
      _videoController = newController;
      _controllerNotifier.value = newController;
      _videoAccess = access;
      _selectedQualityNotifier.value = resolvedLabel;
      _playbackWakelock.attach(newController);
      _recoveryCoordinator.updateAccess(
        expiresAt: access.expiresAt,
        requiresSignedAccess: access.requiresSignedCookies,
      );

      if (shouldResume) {
        await newController.play();
      }
    } catch (_) {
      if (!mounted) {
        await newController.dispose();
        await oldController.dispose();
        return false;
      }
      newController.removeListener(_onVideoTick);
      _videoController = oldController;
      _controllerNotifier.value = oldController;
      _videoAccess = oldAccess;
      _selectedQualityNotifier.value = oldSelectedLabel;
      oldController.addListener(_onVideoTick);
      _playbackWakelock.attach(oldController);
      _recoveryCoordinator.updateAccess(
        expiresAt: oldAccess?.expiresAt,
        requiresSignedAccess: oldAccess?.requiresSignedCookies ?? false,
      );
      await newController.dispose();
      if (shouldResume) {
        try {
          await oldController.play();
        } catch (_) {
          // The old access may already be expired.
        }
      }
      return false;
    }

    try {
      await oldController.dispose();
    } catch (_) {
      // The replacement is already active; disposal failure is non-fatal.
    }
    _reportPlaybackState(newController.value.isPlaying);
    if (mounted) {
      setState(() {
        _errorMessage = null;
        _recoveryMessageNotifier.value = null;
      });
    }
    _diagnostics?.recordDiagnostic(
      'video_player',
      'video_controller_replacement',
      'success',
      attributes: <String, Object?>{
        'initialized': newController.value.isInitialized,
        'playing': newController.value.isPlaying,
      },
    );
    return true;
  }

  ChapterVideoQualityOption? _qualityForLabel(
    ChapterVideoAccessModel access,
    String label,
  ) {
    if (label == 'Auto') {
      return null;
    }
    for (final ChapterVideoQualityOption quality in access.qualities) {
      if (quality.label == label) {
        return quality;
      }
    }
    return null;
  }

  Future<void> _retryPlayback() async {
    final bool recovered = await _recoveryCoordinator.recoverNow(
      refreshAccess: true,
    );
    if (!recovered && mounted) {
      setState(() {
        _recoveryMessageNotifier.value =
            'Unable to resume video. Check your connection and tap Retry.';
      });
    }
  }

  void _handleRecoveryExhausted(HlsPlaybackRecoveryReason reason) {
    if (!mounted) {
      return;
    }
    setState(() {
      _recoveryMessageNotifier.value =
          'Video playback was interrupted. Tap Retry to continue.';
    });
  }

  void _handlePlaybackIntentChanged(bool shouldPlay) {
    _playbackIntent = shouldPlay;
  }

  void _showQualityChangeError() {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to change video quality.')),
    );
  }

  Future<void> _openFullscreen() async {
    final VideoPlayerController? controller = _videoController;

    if (controller == null || !controller.value.isInitialized || !mounted) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ChapterVideoFullscreenView(
          controller: controller,
          controllerListenable: _controllerNotifier,
          hasWatchedFullyListenable: _hasWatchedFullyNotifier,
          progressLabel: widget.detail.videoProgressLabel,
          fallbackPositionLabel: widget.detail.watchedTimeLabel,
          fallbackDurationLabel: widget.detail.totalTimeLabel,
          showSettings: true,
          qualityOptions:
              _videoAccess?.qualities ?? const <ChapterVideoQualityOption>[],
          selectedQualityListenable: _selectedQualityNotifier,
          onQualityChanged: _changeQuality,
          recoveryMessageListenable: _recoveryMessageNotifier,
          onRetry: _retryPlayback,
          onPlayRequested: _ensureRewardGatePassed,
          onPlaybackIntentChanged: _handlePlaybackIntentChanged,
        ),
      ),
    );

    /*
   * The fullscreen page restores portrait before it
   * closes. Rebuild this video card using the restored
   * portrait dimensions.
   */
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: ValueListenableBuilder<VideoPlayerController?>(
          valueListenable: _controllerNotifier,
          builder:
              (
                BuildContext context,
                VideoPlayerController? controller,
                Widget? child,
              ) {
                if (controller == null || !controller.value.isInitialized) {
                  return _VideoPlaceholder(
                    isLoading: _isInitializing,
                    errorMessage: _errorMessage,
                    onPlayTap: _play,
                  );
                }

                return ChapterVideoPlayerSurface(
                  controller: controller,
                  hasWatchedFullyListenable: _hasWatchedFullyNotifier,
                  progressLabel: widget.detail.videoProgressLabel,
                  fallbackPositionLabel: widget.detail.watchedTimeLabel,
                  fallbackDurationLabel: widget.detail.totalTimeLabel,
                  showSettings: true,
                  qualityOptions:
                      _videoAccess?.qualities ??
                      const <ChapterVideoQualityOption>[],
                  selectedQualityListenable: _selectedQualityNotifier,
                  onQualityChanged: _changeQuality,
                  recoveryMessageListenable: _recoveryMessageNotifier,
                  onRetry: _retryPlayback,
                  onPlayRequested: _ensureRewardGatePassed,
                  onPlaybackIntentChanged: _handlePlaybackIntentChanged,
                  onFullscreenTap: _openFullscreen,
                );
              },
        ),
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onPlayTap;

  const _VideoPlaceholder({
    required this.isLoading,
    required this.onPlayTap,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.chapterVideoDark,
            AppColors.chapterVideoDeep,
          ],
        ),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator(color: AppColors.homeLime)
            : GestureDetector(
                onTap: onPlayTap,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 64.w,
                      height: 64.w,
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.42),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.white,
                        size: 38.w,
                      ),
                    ),
                    if (errorMessage != null) ...<Widget>[
                      SizedBox(height: 12.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: AppFont.font13.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
