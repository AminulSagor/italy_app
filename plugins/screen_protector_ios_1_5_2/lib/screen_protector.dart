import 'dart:async';

import 'package:flutter/services.dart';
import 'package:screen_protector/extension/color_extension.dart';

class ScreenProtector {
  static const MethodChannel _channel = MethodChannel('screen_protector');

  static void Function()? _onScreenshotListener;
  static void Function(bool)? _onScreenRecordListener;
  static void Function(Map<String, dynamic>)? _onDiagnosticEventListener;

  static void _installMethodCallHandler() {
    _channel.setMethodCallHandler(_methodCallHandler);
  }

  /// Add callback actions when screenshot or screen record events received,
  /// Supported for iOS only, do nothing when run on Android.
  static void addListener(
    void Function()? screenshotListener,
    void Function(bool)? screenRecordListener,
  ) async {
    _onScreenshotListener = screenshotListener;
    _onScreenRecordListener = screenRecordListener;

    _installMethodCallHandler();
    await _channel.invokeMethod('addListener');
  }

  /// Configures the iOS-only Flutter root attachment strategy and diagnostics.
  /// Other platforms ignore this method.
  static Future<bool> configureIosRuntime({
    required bool appAttachEnabled,
    required bool diagnosticsEnabled,
    required String diagnosticSessionId,
  }) async {
    _installMethodCallHandler();
    final dynamic result = await _channel.invokeMethod(
      'configureIosRuntime',
      <String, dynamic>{
        'appAttachEnabled': appAttachEnabled,
        'diagnosticsEnabled': diagnosticsEnabled,
        'diagnosticSessionId': diagnosticSessionId,
      },
    );
    return result == true;
  }

  /// Captures scene, window, controller, and Flutter-root state on iOS.
  /// Used only for diagnosing rendering failures around native full-screen UI.
  static Future<void> captureIosRenderingSnapshot(String trigger) async {
    await _channel.invokeMethod(
      'captureIosRenderingSnapshot',
      <String, dynamic>{'trigger': trigger},
    );
  }

  /// Temporarily removes iOS secure-view screenshot protection while native
  /// full-screen UI owns the window.
  static Future<bool> suspendIosScreenshotProtection() async {
    final dynamic result = await _channel.invokeMethod(
      'suspendIosScreenshotProtection',
    );
    return result == true;
  }

  /// Restores protection to the same Flutter root after native UI dismisses.
  static Future<bool> resumeIosScreenshotProtection() async {
    final dynamic result = await _channel.invokeMethod(
      'resumeIosScreenshotProtection',
    );
    return result == true;
  }

  static void setDiagnosticEventListener(
    void Function(Map<String, dynamic>)? listener,
  ) {
    _onDiagnosticEventListener = listener;
    _installMethodCallHandler();
  }

  /// Remove listeners
  static void _removeListener() {
    _onScreenshotListener = null;
    _onScreenRecordListener = null;
  }

  /// Remove observers
  /// Supported for iOS only, do nothing when run on Android.
  static void removeListener() async {
    _removeListener();
    await _channel.invokeMethod('removeListener');
  }

  static Future<dynamic> _methodCallHandler(MethodCall call) async {
    if (call.method == 'onScreenshot') {
      if (null != _onScreenshotListener) {
        _onScreenshotListener!();
      }
    } else if (call.method == 'onScreenRecord') {
      dynamic isCaptured = call.arguments;
      if (null != _onScreenRecordListener &&
          isCaptured != null &&
          isCaptured is bool) {
        _onScreenRecordListener!(isCaptured);
      }
    } else if (call.method == 'onDiagnosticEvent') {
      final dynamic arguments = call.arguments;
      if (arguments is Map && _onDiagnosticEventListener != null) {
        _onDiagnosticEventListener!(Map<String, dynamic>.from(arguments));
      }
    }
  }

  /// Supported for Android only, do nothing when run on iOS.
  static Future<void> protectDataLeakageOn() async {
    return await _channel.invokeMethod('protectDataLeakageOn');
  }

  /// Supported for Android and iOS.
  static Future<void> protectDataLeakageOff() async {
    return await _channel.invokeMethod('protectDataLeakageOff');
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithBlur() async {
    return await _channel.invokeMethod('protectDataLeakageWithBlur');
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithBlurOff() async {
    return await _channel.invokeMethod('protectDataLeakageWithBlurOff');
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithImage(String imageName) async {
    return await _channel.invokeMethod('protectDataLeakageWithImage', {
      'name': imageName,
    });
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithImageOff() async {
    return await _channel.invokeMethod('protectDataLeakageWithImageOff');
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithColor(Color color) async {
    return await _channel.invokeMethod('protectDataLeakageWithColor', {
      'hexColor': color.toHex(),
    });
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<void> protectDataLeakageWithColorOff() async {
    return await _channel.invokeMethod('protectDataLeakageWithColorOff');
  }

  /// Supported for Android and iOS.
  static Future<void> preventScreenshotOn() async {
    return await _channel.invokeMethod('preventScreenshotOn');
  }

  /// Supported for Android and iOS.
  static Future<void> preventScreenshotOff() async {
    return await _channel.invokeMethod('preventScreenshotOff');
  }

  /// Supported for iOS only, do nothing when run on Android.
  static Future<bool> isRecording() async {
    return await _channel.invokeMethod('isRecording');
  }
}
