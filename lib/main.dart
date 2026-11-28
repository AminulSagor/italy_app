import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'core/bindings/initial_bindings.dart';
import 'core/bootstrap/app_bootstrap_controller.dart';
import 'core/bootstrap/startup_diagnostics.dart';
import 'core/localization/translation_service.dart';
import 'core/services/callkit_background_action_handler.dart';
import 'core/services/callkit_incoming_service.dart';
import 'core/services/callkit_pending_action_store.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/crash_error_policy.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/learning_activity_tracker_service.dart';
import 'core/services/screen_protection_service.dart';
import 'core/services/token_service.dart';
import 'core/themes/app_theme.dart';
import 'core/widgets/connectivity_offline_view.dart';
import 'features/messages/sub-feature/call/widgets/global_call_status_card.dart';
import 'core/widgets/navbar_and_appbar_wrapper/navbar_and_appbar_wrapper_controller.dart';
import 'features/home/controllers/home_controller.dart';
import 'features/messages/sub-feature/call/controllers/message_call_controller.dart';
import 'features/messages/sub-feature/call/service/call_socket_service.dart';
import 'features/messages/sub-feature/call/service/incoming_call_coordinator.dart';
import 'routes/routes.dart';

Future<FirebaseApp>? _firebaseInitialization;
Future<void>? _callkitBackgroundRegistration;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  DartPluginRegistrant.ensureInitialized();
  await Firebase.initializeApp();

  final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);

  // Show the native incoming-call screen and start its ringtone first.
  await CallkitIncomingService.showIncomingCallFromBackgroundMessage(message);

  final String type = data['type']?.toString().trim() ?? '';

  final String callId = data['callId']?.toString().trim() ?? '';

  if (type != 'incoming_call' || callId.isEmpty) {
    return;
  }

  try {
    await dotenv.load(fileName: '.env');

    final TokenService tokenService = await TokenService().init();

    final CallSocketService callService = CallSocketService(
      tokenService: tokenService,
    );

    // Background isolates should use HTTP, not the foreground socket.
    await callService.acknowledgeIncomingCallOverHttp(callId: callId);
  } catch (_) {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final bool started = await _startApplication();
  if (!started) {
    runApp(const _StartupRecoveryApp());
  }
}

Future<bool> _startApplication() async {
  if (Firebase.apps.isEmpty) {
    try {
      final Future<FirebaseApp> initialization = _firebaseInitialization ??=
          Firebase.initializeApp();
      await StartupDiagnostics.trace<void>('firebase', () async {
        await initialization;
      }, timeout: const Duration(seconds: 15));
    } catch (_) {
      // Firebase-backed features may recover when the underlying platform
      // initialization completes. They are not allowed to hide the app UI.
    }
  }

  if (Firebase.apps.isNotEmpty) {
    await _runOptionalStartupStage(
      'crashlytics',
      _configureCrashlytics,
      timeout: const Duration(seconds: 5),
    );
  }

  await _runOptionalStartupStage('fcm_background_handler', () async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  });
  await _runOptionalStartupStage(
    'callkit_background_handler',
    () => _callkitBackgroundRegistration ??=
        FlutterCallkitIncoming.onBackgroundMessage(
          callkitBackgroundActionHandler,
        ),
    timeout: const Duration(seconds: 5),
  );

  await _runOptionalStartupStage(
    'local_notifications',
    LocalNotificationService.instance.initialize,
    timeout: const Duration(seconds: 5),
  );
  await _runOptionalStartupStage('notification_listeners', () async {
    LocalNotificationService.instance.listenToForegroundMessages();
  });

  try {
    await StartupDiagnostics.trace<void>(
      'core_dependencies',
      AppBootstrapController.init,
    );
  } catch (_) {
    return false;
  }

  /*
   * Register TokenService-dependent call services before
   * CallKit callbacks try to access them through Get.find().
   */
  try {
    await StartupDiagnostics.trace<void>('initial_bindings', () async {
      InitialBindings().dependencies();
    });
  } catch (_) {
    return false;
  }

  final ConnectivityService connectivityService =
      Get.isRegistered<ConnectivityService>()
      ? Get.find<ConnectivityService>()
      : Get.put<ConnectivityService>(ConnectivityService(), permanent: true);

  await _runOptionalStartupStage(
    'connectivity',
    connectivityService.init,
    timeout: const Duration(seconds: 7),
  );

  // Attach foreground FCM and CallKit event listeners before the first frame
  // so the first incoming call after installation cannot be missed.
  await _runOptionalStartupStage(
    'callkit_listeners',
    _initializeCallKitListeners,
    timeout: const Duration(seconds: 5),
  );

  if (!Get.isRegistered<ScreenProtectionService>()) {
    Get.put<ScreenProtectionService>(
      ScreenProtectionService(),
      permanent: true,
    );
  }

  await StartupDiagnostics.breadcrumb('run_app');
  runApp(ItalyApp(initialRoute: AppPages.initial));

  /*
   * Wait until GetMaterialApp and its navigator are mounted.
   * This is required when answering a CallKit call from
   * background or terminated state.
   */
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(StartupDiagnostics.breadcrumb('first_frame'));
    unawaited(AppBootstrapController.initializeAdvertising());
    unawaited(_completeCallKitStartup());
  });

  return true;
}

Future<void> _runOptionalStartupStage(
  String stage,
  Future<void> Function() operation, {
  Duration? timeout,
}) async {
  try {
    await StartupDiagnostics.trace<void>(stage, operation, timeout: timeout);
  } catch (_) {
    // Optional integrations recover independently and must not prevent the
    // application from drawing its first frame.
  }
}

class _StartupRecoveryApp extends StatefulWidget {
  const _StartupRecoveryApp();

  @override
  State<_StartupRecoveryApp> createState() => _StartupRecoveryAppState();
}

class _StartupRecoveryAppState extends State<_StartupRecoveryApp> {
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    final bool started = await _startApplication();
    if (!started && mounted) {
      setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.sync_problem, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'The app could not finish starting.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please check your device storage and try again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _retrying ? null : _retry,
                    child: Text(_retrying ? 'Trying again…' : 'Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _configureCrashlytics() async {
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    kReleaseMode,
  );

  final FlutterExceptionHandler? previousFlutterErrorHandler =
      FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kReleaseMode) {
      final bool isRecoverable = CrashErrorPolicy.isRecoverable(
        details.exception,
        details.stack ?? StackTrace.empty,
      );

      unawaited(
        isRecoverable
            ? FirebaseCrashlytics.instance.recordFlutterError(details)
            : FirebaseCrashlytics.instance.recordFlutterFatalError(details),
      );
      return;
    }

    previousFlutterErrorHandler?.call(details);
  };

  final ErrorCallback? previousPlatformErrorHandler =
      PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    if (kReleaseMode) {
      final bool isRecoverable = CrashErrorPolicy.isRecoverable(
        error,
        stackTrace,
      );

      unawaited(
        FirebaseCrashlytics.instance.recordError(
          error,
          stackTrace,
          fatal: !isRecoverable,
        ),
      );
      return true;
    }

    return previousPlatformErrorHandler?.call(error, stackTrace) ?? false;
  };
}

Future<void> _initializeCallKitListeners() async {
  await CallkitIncomingService.initialize(
    onIncoming: (String callId, Map<String, dynamic> data) async {
      if (!Get.isRegistered<IncomingCallCoordinator>()) {
        return;
      }

      final IncomingCallCoordinator coordinator =
          Get.find<IncomingCallCoordinator>();

      // PushKit has already shown CallKit at this point. On iOS the Flutter
      // route stays unavailable while locked, so acknowledge independently of
      // route restoration and let the caller advance to ringing immediately.
      if (Platform.isIOS) {
        unawaited(_acknowledgeIosCallKitIncoming(coordinator, callId));
      }

      unawaited(
        coordinator.openNativeIncomingCall(callId: callId, callData: data),
      );
    },
    onAccept: (String callId, Map<String, dynamic> data) async {
      if (!Get.isRegistered<IncomingCallCoordinator>()) {
        await CallkitIncomingService.endNativeSubsystemOnly(callId);
        return;
      }

      unawaited(
        Get.find<IncomingCallCoordinator>().acceptNativeCall(
          callId: callId,
          callData: data,
        ),
      );
    },
    onDecline: (String callId, Map<String, dynamic> data) async {
      try {
        await Get.find<CallSocketService>().rejectCall(callId: callId);
      } catch (_) {
      } finally {
        // A missing call is already terminal on the server. Always remove the
        // corresponding native/Flutter incoming UI so another decline action
        // cannot be emitted for the same stale call.
        if (Get.isRegistered<IncomingCallCoordinator>()) {
          Get.find<IncomingCallCoordinator>().dismissIncomingCall(callId);
        }
        await CallkitPendingActionStore.clearDeclinedCall();
      }
    },
    onTimeout: (String callId, Map<String, dynamic> data) async {
      try {
        await Get.find<CallSocketService>().timeoutCall(callId: callId);
      } catch (_) {
      } finally {
        if (Get.isRegistered<IncomingCallCoordinator>()) {
          Get.find<IncomingCallCoordinator>().dismissIncomingCall(callId);
        }
        await CallkitIncomingService.endNativeSubsystemOnly(callId);
      }
    },
    onMute: (String callId, bool isMuted) async {
      if (Get.isRegistered<MessageCallController>()) {
        await Get.find<MessageCallController>().setMutedFromNative(
          callId,
          isMuted,
        );
      }
    },
    onEnded: (String callId, Map<String, dynamic> data) async {
      if (CallkitIncomingService.consumeRemoteTermination(callId)) {
        return;
      }

      if (Get.isRegistered<MessageCallController>()) {
        Get.find<MessageCallController>().closeFromNativeEnd(callId);
      }

      await CallkitPendingActionStore.saveEndedCall(
        callId: callId,
        callData: data,
      );
      try {
        final CallSocketService socketService = Get.find<CallSocketService>();
        await socketService.endCallOverHttp(callId: callId);
        await CallkitPendingActionStore.clearEndedCall();
      } on CallSocketException catch (error) {
        if (error.code == 'CALL_NOT_FOUND' ||
            error.code == 'CALL_CANNOT_BE_ENDED') {
          await CallkitPendingActionStore.clearEndedCall();
        }
      } catch (_) {
      } finally {
        await CallkitPendingActionStore.clearAcceptedCall();
      }
    },
  );
}

Future<void> _acknowledgeIosCallKitIncoming(
  IncomingCallCoordinator coordinator,
  String callId,
) async {
  try {
    await coordinator.acknowledgeNativeIncomingCall(callId);
  } catch (_) {}
}

Future<void> _completeCallKitStartup() async {
  final PendingEndedCall? pendingEnd =
      await CallkitPendingActionStore.takeEndedCall();
  if (pendingEnd != null) {
    if (!Get.isRegistered<CallSocketService>()) {
      await CallkitPendingActionStore.saveEndedCall(
        callId: pendingEnd.callId,
        callData: pendingEnd.callData,
      );
    } else {
      try {
        await Get.find<CallSocketService>().endCallOverHttp(
          callId: pendingEnd.callId,
        );
      } on CallSocketException catch (error) {
        if (error.code != 'CALL_NOT_FOUND' &&
            error.code != 'CALL_CANNOT_BE_ENDED') {
          await CallkitPendingActionStore.saveEndedCall(
            callId: pendingEnd.callId,
            callData: pendingEnd.callData,
          );
        }
      } catch (_) {
        await CallkitPendingActionStore.saveEndedCall(
          callId: pendingEnd.callId,
          callData: pendingEnd.callData,
        );
      }
    }
  }

  final PendingDeclinedCall? pendingDecline =
      await CallkitPendingActionStore.takeDeclinedCall();
  if (pendingDecline != null) {
    if (!Get.isRegistered<CallSocketService>()) {
      await CallkitPendingActionStore.saveDeclinedCall(
        callId: pendingDecline.callId,
        callData: pendingDecline.callData,
      );
    } else {
      try {
        await Get.find<CallSocketService>().rejectCallOverHttp(
          callId: pendingDecline.callId,
        );
        await CallkitIncomingService.endNativeSubsystemOnly(
          pendingDecline.callId,
        );
      } on CallSocketException catch (error) {
        if (error.code == 'CALL_NOT_FOUND') {
          await CallkitIncomingService.endNativeSubsystemOnly(
            pendingDecline.callId,
          );
        } else {
          await CallkitPendingActionStore.saveDeclinedCall(
            callId: pendingDecline.callId,
            callData: pendingDecline.callData,
          );
        }
      } catch (_) {
        await CallkitPendingActionStore.saveDeclinedCall(
          callId: pendingDecline.callId,
          callData: pendingDecline.callData,
        );
      }
    }
  }

  if (Get.isRegistered<IncomingCallCoordinator>()) {
    final IncomingCallCoordinator coordinator =
        Get.find<IncomingCallCoordinator>();

    unawaited(
      coordinator.restorePendingAcceptedCall(
        waitForBackgroundHandler: Platform.isIOS
            ? const Duration(seconds: 15)
            : const Duration(milliseconds: 800),
      ),
    );

    unawaited(coordinator.restoreNativeIncomingCall());
  }
}

class ItalyApp extends StatelessWidget {
  final String initialRoute;

  const ItalyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 884),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final TranslationService translationService =
            Get.find<TranslationService>();

        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'gen_italir_pothe'.tr,
          translations: translationService,
          locale: translationService.currentLocale,
          fallbackLocale: TranslationService.fallbackLocale,
          theme: AppTheme.lightTheme,
          getPages: AppPages.pages,

          builder: (BuildContext context, Widget? navigator) {
            final Widget navigatorChild = navigator ?? const SizedBox.shrink();

            final ConnectivityService? connectivityService =
                Get.isRegistered<ConnectivityService>()
                ? Get.find<ConnectivityService>()
                : null;

            final IncomingCallCoordinator? callCoordinator =
                Get.isRegistered<IncomingCallCoordinator>()
                ? Get.find<IncomingCallCoordinator>()
                : null;

            if (connectivityService == null && callCoordinator == null) {
              return navigatorChild;
            }

            return Obx(() {
              final bool isOffline = connectivityService?.isOffline ?? false;

              final bool showCallCard =
                  callCoordinator != null &&
                  callCoordinator.hasPresentedCall.value &&
                  !callCoordinator.isPresentedCallScreenVisible.value;

              return ConnectivityOfflineGate(
                isOffline: isOffline,
                header: showCallCard ? const GlobalCallStatusCard() : null,
                child: showCallCard
                    ? MediaQuery(
                        data: MediaQuery.of(
                          context,
                        ).removePadding(removeTop: true),
                        child: navigatorChild,
                      )
                    : navigatorChild,
              );
            });
          },

          routingCallback: (Routing? routing) {
            final String? currentRoute = routing?.current;

            if (currentRoute?.isNotEmpty == true &&
                routing?.isDialog != true &&
                routing?.isBottomSheet != true &&
                Get.isRegistered<ScreenProtectionService>()) {
              unawaited(
                Get.find<ScreenProtectionService>().updateForRoute(
                  currentRoute,
                ),
              );
            }

            if (Get.isRegistered<LearningActivityTrackerService>()) {
              Get.find<LearningActivityTrackerService>().handleRoute(
                currentRoute,
              );
            }

            if (currentRoute == AppRoutes.wrapper &&
                Get.isRegistered<NavbarAndAppbarWrapperController>() &&
                Get.find<NavbarAndAppbarWrapperController>()
                        .currentIndex
                        .value ==
                    0 &&
                Get.isRegistered<HomeController>()) {
              unawaited(
                Get.find<NavbarAndAppbarWrapperController>()
                    .refreshHomeDashboard(),
              );
            }
          },

          initialRoute: initialRoute,
        );
      },
    );
  }
}
