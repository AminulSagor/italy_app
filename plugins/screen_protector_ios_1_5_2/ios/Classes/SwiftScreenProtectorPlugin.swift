import Flutter
import UIKit
import ScreenProtectorKit

enum ScrennProtectorMethod: String {
    case protectDataLeakageWithBlur
    case protectDataLeakageWithBlurOff
    case protectDataLeakageWithImage
    case protectDataLeakageWithImageOff
    case protectDataLeakageWithColor
    case protectDataLeakageWithColorOff
    case protectDataLeakageOff
    case preventScreenshotOn
    case preventScreenshotOff
    case preventScreenRecordOn
    case preventScreenRecordOff
    case addListener
    case removeListener
    case isRecording
    case configureIosRuntime
    case captureIosRenderingSnapshot
    case suspendIosScreenshotProtection
    case resumeIosScreenshotProtection
}

public class SwiftScreenProtectorPlugin: NSObject, FlutterPlugin {
    private static let flutterRootViewDidAttachNotification = Notification.Name(
        "com.italirpothe.flutterRootViewDidAttach"
    )
    private static let appAttachRequestNotification = Notification.Name(
        "com.italirpothe.requestFlutterRootViewAttach"
    )
    private static let flutterRootControllerRepairRequestNotification = Notification.Name(
        "com.italirpothe.requestFlutterRootControllerRepair"
    )
    private static var channel: FlutterMethodChannel? = nil
    private let protectKit: ScreenProtectorKit
    private let rootViewResolver: FlutterRootViewResolver
    private var protectMode: ScreenProtectorMode = .none
    private var isPreventScreenshotEnabled = false
    private var isScreenshotProtectionSuspended = false
    private var isAppAttachEnabled = false
    private var diagnosticsEnabled = false
    private var diagnosticSessionId = ""
    private weak var protectedRootView: UIView?
    private var rootViewDidAttachObserver: NSObjectProtocol?
    private var sceneLifecycleObservers: [NSObjectProtocol] = []
    private var isScreenshotResumeInProgress = false

    init(
        _ screenProtector: ScreenProtectorKit,
        rootViewResolver: FlutterRootViewResolver
    ) {
        self.protectKit = screenProtector
        self.rootViewResolver = rootViewResolver
        super.init()

        rootViewDidAttachObserver = NotificationCenter.default.addObserver(
            forName: Self.flutterRootViewDidAttachNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleFlutterRootViewDidAttach(notification)
        }
        observeSceneLifecycle()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        SwiftScreenProtectorPlugin.channel = FlutterMethodChannel(name: "screen_protector", binaryMessenger: registrar.messenger())

        let rootViewResolver = FlutterRootViewResolver()
        let initialTarget = rootViewResolver.resolveTarget()
        let kit = ScreenProtectorKit(window: initialTarget?.window)
        kit.setRootViewResolver(rootViewResolver)
        ScreenProtectorKit.initial(with: initialTarget?.rootView)
        let instance = SwiftScreenProtectorPlugin(
            kit,
            rootViewResolver: rootViewResolver
        )

        registrar.addMethodCallDelegate(instance, channel: SwiftScreenProtectorPlugin.channel!)
        registrar.addApplicationDelegate(instance)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if Thread.isMainThread {
            handleFunc(call, result: result)
            return
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.handleFunc(call, result: result)
        }
    }

    public func applicationWillResignActive(_ application: UIApplication) {
        emitDiagnostic(
            event: "application_will_resign_active",
            status: "observed"
        )
        updateFlutterProtectionTargetIfNeeded()
        applyDataLeakageProtection()
    }

    public func applicationDidBecomeActive(_ application: UIApplication) {
        emitDiagnostic(
            event: "application_did_become_active",
            status: "observed"
        )
        if isAppAttachEnabled {
            requestAppAttach()
        }
        updateFlutterProtectionTargetIfNeeded()
        clearDataLeakageProtection()
    }

    deinit {
        if let rootViewDidAttachObserver {
            NotificationCenter.default.removeObserver(rootViewDidAttachObserver)
        }
        for observer in sceneLifecycleObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        protectKit.removeAllObserver()
        protectKit.disablePreventScreenshot()
        protectKit.disablePreventScreenRecording()
        clearDataLeakageProtection()
    }
}

private extension SwiftScreenProtectorPlugin {
    func handleFunc(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? Dictionary<String, String>

        switch ScrennProtectorMethod(rawValue: call.method) {
        case .protectDataLeakageWithBlur:
            setDataLeakageProtectMode(.blur)
            result(true)
            break
        case .protectDataLeakageWithBlurOff:
            if case .blur = protectMode {
                protectMode = .none
            }
            protectKit.disableBlurScreen()
            result(true)
            break
        case .protectDataLeakageWithImage:
            setDataLeakageProtectMode(.image(name: args?["name"] ?? "LaunchImage"))
            result(true)
            break
        case .protectDataLeakageWithImageOff:
            if case .image = protectMode {
                protectMode = .none
            }
            protectKit.disableImageScreen()
            result(true)
            break
        case .protectDataLeakageWithColor:
            guard let hexColor = args?["hexColor"] else {
                result(false)
                return
            }
            setDataLeakageProtectMode(.color(hex: hexColor))
            result(true)
            break
        case .protectDataLeakageWithColorOff:
            if case .color = protectMode {
                protectMode = .none
            }
            protectKit.disableColorScreen()
            result(true)
            break
        case .protectDataLeakageOff:
            protectMode = .none
            clearDataLeakageProtection()
            result(true)
            break
        case .preventScreenshotOn:
            isPreventScreenshotEnabled = true
            restoreRouteSuspendedScreenshotProtectionIfNeeded()
            let didApply = updateFlutterProtectionTargetIfNeeded()
            emitDiagnostic(
                event: "screenshot_protection_enabled",
                status: didApply ? "success" : "failure"
            )
            result(didApply)
            break
        case .preventScreenshotOff:
            disableScreenshotProtectionWithSurfaceRecovery(result: result)
            break
        case .preventScreenRecordOn:
            updateFlutterWindowIfNeeded()
            protectKit.enabledPreventScreenRecording()
            emitDiagnostic(
                event: "screen_recording_protection_enabled",
                status: "success"
            )
            result(true)
            break
        case .preventScreenRecordOff:
            updateFlutterWindowIfNeeded()
            protectKit.disablePreventScreenRecording()
            emitDiagnostic(
                event: "screen_recording_protection_disabled",
                status: "success"
            )
            result(true)
            break
        case .addListener:
            protectKit.screenshotObserver { [weak channel = SwiftScreenProtectorPlugin.channel] in
                channel?.invokeMethod("onScreenshot", arguments: nil)
            }
            if #available(iOS 11.0, *) {
                protectKit.screenRecordObserver { [weak channel = SwiftScreenProtectorPlugin.channel] isCaptured in
                    channel?.invokeMethod("onScreenRecord", arguments: isCaptured)
                }
            }
            result("listened")
            break
        case .removeListener:
            protectKit.removeAllObserver()
            result("removed")
            break
        case .isRecording:
            if #available(iOS 11.0, *) {
                result(protectKit.screenIsRecording())
            } else {
                result(false)
            }
            break
        case .configureIosRuntime:
            configureIosRuntime(call.arguments, result: result)
            break
        case .captureIosRenderingSnapshot:
            let arguments = call.arguments as? [String: Any]
            let trigger = arguments?["trigger"] as? String ?? "unknown"
            captureRenderingSnapshot(trigger: trigger)
            result(true)
            break
        case .suspendIosScreenshotProtection:
            if !isPreventScreenshotEnabled || isScreenshotProtectionSuspended {
                result(true)
                break
            }
            captureRenderingSnapshot(trigger: "before_protection_suspend")
            let didSuspend = protectKit.suspendPreventScreenshotProtection()
            isScreenshotProtectionSuspended = didSuspend
            emitDiagnostic(
                event: "screenshot_protection_suspended_for_native_overlay",
                status: didSuspend ? "success" : "failure"
            )
            captureRenderingSnapshot(trigger: "after_protection_suspend")
            result(didSuspend)
            break
        case .resumeIosScreenshotProtection:
            guard isScreenshotProtectionSuspended else {
                result(true)
                break
            }
            resumeScreenshotProtectionAfterNativeOverlay(result: result)
            break
        default:
            result(false)
            break
        }
    }

    func handleFlutterRootViewDidAttach(_ notification: Notification) {
        guard isAppAttachEnabled else { return }
        guard let window = notification.object as? UIWindow,
              let rootView = notification.userInfo?["rootView"] as? UIView else {
            emitDiagnostic(event: "app_attach", status: "failure")
            return
        }

        rootViewResolver.updateAppAttached(rootView: rootView, window: window)
        let didApply = updateFlutterProtectionTargetIfNeeded(
            target: (rootView: rootView, window: window)
        )
        emitDiagnostic(
            event: "app_attach",
            status: didApply ? "success" : "failure",
            attributes: [
                "window_visible": !window.isHidden,
                "root_attached_to_window": rootView.window === window,
            ]
        )
    }

    @discardableResult
    func updateFlutterProtectionTargetIfNeeded(
        target explicitTarget: (rootView: UIView, window: UIWindow)? = nil
    ) -> Bool {
        guard let target = explicitTarget ?? rootViewResolver.resolveTarget() else {
            emitDiagnostic(
                event: "flutter_root_view_resolution",
                status: "failure"
            )
            return false
        }

        if protectKit.window !== target.window {
            protectKit.window = target.window
        }

        guard isPreventScreenshotEnabled,
              !isScreenshotProtectionSuspended,
              protectedRootView !== target.rootView else {
            return true
        }

        if protectKit.enabledPreventScreenshot(for: target.rootView) {
            protectedRootView = target.rootView
            emitDiagnostic(
                event: "protection_target_updated",
                status: "success",
                attributes: [
                    "strategy": isAppAttachEnabled
                        ? "app_attach"
                        : "scene_discovery",
                    "window_visible": !target.window.isHidden,
                ]
            )
            return true
        }
        emitDiagnostic(event: "protection_target_updated", status: "failure")
        return false
    }

    func updateFlutterWindowIfNeeded() {
        guard let target = rootViewResolver.resolveTarget() else {
            return
        }

        if protectKit.window !== target.window {
            protectKit.window = target.window
        }
    }

    func disableScreenshotProtection() {
        let targetView = protectedRootView ?? rootViewResolver.resolveTarget()?.rootView
        let didDisable = targetView.map {
            protectKit.disablePreventScreenshot(for: $0)
        } ?? false

        if !didDisable {
            protectKit.disablePreventScreenshot()
        }

        protectedRootView = nil
    }

    func restoreRouteSuspendedScreenshotProtectionIfNeeded() {
        guard isScreenshotProtectionSuspended else { return }

        if
            let target = rootViewResolver.resolveTarget(),
            let protectedRootView,
            protectedRootView === target.rootView,
            hasValidGeometry(target.rootView)
        {
            protectKit.resumePreventScreenshotProtection()
        } else {
            // The protected surface changed while protection was suspended.
            // Clear the stale native reference and let the regular enable path
            // install protection on the currently attached FlutterView.
            protectKit.disablePreventScreenshot()
            self.protectedRootView = nil
        }
        isScreenshotProtectionSuspended = false
    }

    /// ScreenProtectorKit can collapse the FlutterView while removing its
    /// secure hierarchy. This is the same UIKit failure that can happen after
    /// dismissing a rewarded ad, so recover it by replacing only the Flutter
    /// controller while preserving the running engine and Dart navigation.
    func disableScreenshotProtectionWithSurfaceRecovery(
        result: @escaping FlutterResult
    ) {
        captureRenderingSnapshot(trigger: "before_protection_disable")
        let oldRootView = protectedRootView ?? rootViewResolver.resolveTarget()?.rootView

        guard let oldRootView else {
            disableScreenshotProtection()
            isPreventScreenshotEnabled = false
            isScreenshotProtectionSuspended = false
            emitDiagnostic(
                event: "screenshot_protection_disabled",
                status: "success_without_flutter_surface"
            )
            result(true)
            return
        }

        // Route changes do not present a native overlay. Use the same safe
        // unwrapping operation that runs before rewarded ads, but keep the
        // native configuration suspended so the next protected route can
        // restore it without rebuilding the Flutter controller.
        let didSuspend = protectKit.suspendPreventScreenshotProtection()
        isScreenshotProtectionSuspended = didSuspend
        if !didSuspend {
            emitDiagnostic(
                event: "screenshot_protection_disabled",
                status: "safe_suspension_failed"
            )
            // Never fall back to physically removing the secure hierarchy.
            // That operation is the known cause of a collapsed FlutterView.
            result(false)
            return
        }
        isPreventScreenshotEnabled = false

        // Removing the secure UITextField hierarchy completes on a later run
        // loop. Inspect the resulting surface only after UIKit has settled.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self else {
                result(false)
                return
            }

            if
                let target = self.rootViewResolver.resolveTarget(),
                self.hasValidGeometry(target.rootView)
            {
                self.finishScreenshotProtectionDisable(
                    target: target,
                    recoveryStrategy: didSuspend
                        ? "route_protection_suspension"
                        : "existing_flutter_surface",
                    result: result
                )
                return
            }

            let startedAt = CACurrentMediaTime()
            self.emitDiagnostic(
                event: "flutter_surface_collapse_detected",
                status: "repair_required_after_protection_disable",
                attributes: [
                    "old_root_identity": self.objectIdentity(oldRootView),
                ]
            )
            self.captureRenderingSnapshot(
                trigger: "before_protection_disable_controller_reattach"
            )
            NotificationCenter.default.post(
                name: Self.flutterRootControllerRepairRequestNotification,
                object: nil,
                userInfo: [
                    "reason": "zero_sized_flutter_view_after_protection_disable",
                    "oldRootIdentity": self.objectIdentity(oldRootView),
                ]
            )
            self.pollForSurfaceAfterProtectionDisable(
                oldRootView: oldRootView,
                attempt: 1,
                maximumAttempts: 30,
                startedAt: startedAt,
                result: result
            )
        }
    }

    func pollForSurfaceAfterProtectionDisable(
        oldRootView: UIView,
        attempt: Int,
        maximumAttempts: Int,
        startedAt: CFTimeInterval,
        result: @escaping FlutterResult
    ) {
        let target = rootViewResolver.resolveTarget()
        let rootWasReplaced = target.map { $0.rootView !== oldRootView } ?? false
        let geometryReady = target.map { hasValidGeometry($0.rootView) } ?? false
        let elapsedMilliseconds = Int(
            (CACurrentMediaTime() - startedAt) * 1_000
        )

        if let target, rootWasReplaced, geometryReady {
            // Drop any stale ScreenProtectorKit reference to the discarded
            // surface. The replacement must remain unprotected on this route.
            protectKit.disablePreventScreenshot()
            protectedRootView = nil
            isScreenshotProtectionSuspended = false
            finishScreenshotProtectionDisable(
                target: target,
                recoveryStrategy: "flutter_controller_reattach",
                result: result
            )
            return
        }

        if attempt >= maximumAttempts {
            emitDiagnostic(
                event: "protection_disable_surface_recovery",
                status: "timed_out",
                attributes: [
                    "attempts": attempt,
                    "elapsed_ms": elapsedMilliseconds,
                    "root_was_replaced": rootWasReplaced,
                    "geometry_ready": geometryReady,
                    "old_root_identity": objectIdentity(oldRootView),
                    "current_root_identity": target.map {
                        objectIdentity($0.rootView)
                    } ?? "missing",
                ]
            )
            captureRenderingSnapshot(
                trigger: "protection_disable_surface_recovery_timeout"
            )
            result(false)
            return
        }

        if attempt == 1 || attempt % 5 == 0 {
            emitDiagnostic(
                event: "protection_disable_surface_recovery",
                status: "waiting_for_surface",
                attributes: [
                    "attempt": attempt,
                    "elapsed_ms": elapsedMilliseconds,
                    "root_was_replaced": rootWasReplaced,
                    "geometry_ready": geometryReady,
                ]
            )
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self else {
                result(false)
                return
            }
            self.pollForSurfaceAfterProtectionDisable(
                oldRootView: oldRootView,
                attempt: attempt + 1,
                maximumAttempts: maximumAttempts,
                startedAt: startedAt,
                result: result
            )
        }
    }

    func finishScreenshotProtectionDisable(
        target: (rootView: UIView, window: UIWindow),
        recoveryStrategy: String,
        result: @escaping FlutterResult
    ) {
        let surfaceReady = hasValidGeometry(target.rootView)
        emitDiagnostic(
            event: "screenshot_protection_disabled",
            status: surfaceReady ? "success" : "failure",
            attributes: geometryAttributes(
                rootView: target.rootView,
                window: target.window,
                additional: ["recovery_strategy": recoveryStrategy]
            )
        )
        captureRenderingSnapshot(trigger: "after_protection_disable")
        result(surfaceReady)
    }

    func resumeScreenshotProtectionAfterNativeOverlay(
        result: @escaping FlutterResult
    ) {
        guard !isScreenshotResumeInProgress else {
            emitDiagnostic(
                event: "screenshot_protection_resume",
                status: "already_in_progress"
            )
            result(false)
            return
        }
        isScreenshotResumeInProgress = true
        captureRenderingSnapshot(trigger: "before_protection_resume")

        guard let target = rootViewResolver.resolveTarget() else {
            isScreenshotResumeInProgress = false
            emitDiagnostic(
                event: "screenshot_protection_resume",
                status: "flutter_root_missing"
            )
            result(false)
            return
        }

        if hasValidGeometry(target.rootView) {
            finishScreenshotProtectionResume(
                target: target,
                recoveryStrategy: "existing_flutter_surface",
                result: result
            )
            return
        }

        let oldRootView = target.rootView
        let startedAt = CACurrentMediaTime()
        emitDiagnostic(
            event: "flutter_surface_collapse_detected",
            status: "repair_required",
            attributes: geometryAttributes(
                rootView: oldRootView,
                window: target.window,
                additional: [
                    "old_root_identity": objectIdentity(oldRootView),
                ]
            )
        )
        captureRenderingSnapshot(trigger: "before_flutter_controller_reattach")
        NotificationCenter.default.post(
            name: Self.flutterRootControllerRepairRequestNotification,
            object: nil,
            userInfo: [
                "reason": "zero_sized_flutter_view_after_native_overlay",
                "oldRootIdentity": objectIdentity(oldRootView),
            ]
        )
        pollForReattachedFlutterSurface(
            oldRootView: oldRootView,
            attempt: 1,
            maximumAttempts: 30,
            startedAt: startedAt,
            result: result
        )
    }

    func pollForReattachedFlutterSurface(
        oldRootView: UIView,
        attempt: Int,
        maximumAttempts: Int,
        startedAt: CFTimeInterval,
        result: @escaping FlutterResult
    ) {
        let target = rootViewResolver.resolveTarget()
        let rootWasReplaced = target.map { $0.rootView !== oldRootView } ?? false
        let geometryReady = target.map { hasValidGeometry($0.rootView) } ?? false
        let elapsedMilliseconds = Int(
            (CACurrentMediaTime() - startedAt) * 1_000
        )

        if let target, rootWasReplaced, geometryReady {
            emitDiagnostic(
                event: "flutter_controller_reattach",
                status: "surface_ready",
                attributes: geometryAttributes(
                    rootView: target.rootView,
                    window: target.window,
                    additional: [
                        "attempt": attempt,
                        "elapsed_ms": elapsedMilliseconds,
                        "old_root_identity": objectIdentity(oldRootView),
                        "new_root_identity": objectIdentity(target.rootView),
                    ]
                )
            )
            captureRenderingSnapshot(trigger: "after_flutter_controller_reattach")

            // Clear ScreenProtectorKit's suspended reference to the discarded
            // view, then protect the replacement surface as a fresh target.
            protectKit.disablePreventScreenshot()
            protectedRootView = nil
            // Do not immediately wrap the replacement FlutterView. The ad
            // dismissal transition is still completing, and ScreenProtectorKit
            // collapses a freshly attached controller back to 0x0 when its
            // secure UITextField hierarchy is installed at this point. Keep
            // protection logically suspended for this damaged course session.
            // Leaving and later re-entering the protected course area issues
            // a fresh enable request after the UIKit transition has settled.
            isScreenshotProtectionSuspended = true
            finishScreenshotProtectionResume(
                target: target,
                recoveryStrategy: "flutter_controller_reattach",
                reapplyProtection: false,
                result: result
            )
            return
        }

        if attempt >= maximumAttempts {
            isScreenshotResumeInProgress = false
            emitDiagnostic(
                event: "flutter_controller_reattach",
                status: "timed_out",
                attributes: [
                    "attempts": attempt,
                    "elapsed_ms": elapsedMilliseconds,
                    "root_was_replaced": rootWasReplaced,
                    "geometry_ready": geometryReady,
                    "old_root_identity": objectIdentity(oldRootView),
                    "current_root_identity": target.map {
                        objectIdentity($0.rootView)
                    } ?? "missing",
                ]
            )
            captureRenderingSnapshot(trigger: "flutter_controller_reattach_timeout")
            // Keep protection suspended on failure so a stale secure wrapper
            // cannot hide the application again.
            result(false)
            return
        }

        if attempt == 1 || attempt % 5 == 0 {
            emitDiagnostic(
                event: "flutter_controller_reattach",
                status: "waiting_for_surface",
                attributes: [
                    "attempt": attempt,
                    "elapsed_ms": elapsedMilliseconds,
                    "root_was_replaced": rootWasReplaced,
                    "geometry_ready": geometryReady,
                ]
            )
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self else {
                result(false)
                return
            }
            self.pollForReattachedFlutterSurface(
                oldRootView: oldRootView,
                attempt: attempt + 1,
                maximumAttempts: maximumAttempts,
                startedAt: startedAt,
                result: result
            )
        }
    }

    func finishScreenshotProtectionResume(
        target: (rootView: UIView, window: UIWindow),
        recoveryStrategy: String,
        reapplyProtection: Bool = true,
        result: @escaping FlutterResult
    ) {
        if reapplyProtection && isScreenshotProtectionSuspended {
            protectKit.resumePreventScreenshotProtection()
            isScreenshotProtectionSuspended = false
        }
        let didResolve: Bool
        if reapplyProtection {
            didResolve = updateFlutterProtectionTargetIfNeeded(target: target)
        } else {
            didResolve = hasValidGeometry(target.rootView)
            emitDiagnostic(
                event: "screenshot_protection_deferred_after_surface_recovery",
                status: didResolve ? "success" : "failure",
                attributes: geometryAttributes(
                    rootView: target.rootView,
                    window: target.window,
                    additional: [
                        "recovery_strategy": recoveryStrategy,
                        "deferred_until": "next_explicit_protection_enable",
                    ]
                )
            )
        }
        isScreenshotResumeInProgress = false
        emitDiagnostic(
            event: reapplyProtection
                ? "screenshot_protection_resumed_after_native_overlay"
                : "native_overlay_surface_recovery_completed",
            status: didResolve ? "success" : "failure",
            attributes: geometryAttributes(
                rootView: target.rootView,
                window: target.window,
                additional: ["recovery_strategy": recoveryStrategy]
            )
        )
        captureRenderingSnapshot(trigger: "immediately_after_protection_resume")
        DispatchQueue.main.async { [weak self] in
            self?.captureRenderingSnapshot(
                trigger: "next_run_loop_after_protection_resume"
            )
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.captureRenderingSnapshot(
                trigger: "250ms_after_protection_resume"
            )
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.captureRenderingSnapshot(
                trigger: "1s_after_protection_resume"
            )
        }
        result(didResolve)
    }

    func hasValidGeometry(_ rootView: UIView) -> Bool {
        rootView.bounds.width > 0 &&
            rootView.bounds.height > 0 &&
            rootView.frame.width > 0 &&
            rootView.frame.height > 0 &&
            !rootView.isHidden &&
            rootView.alpha > 0 &&
            rootView.window != nil
    }

    func geometryAttributes(
        rootView: UIView,
        window: UIWindow,
        additional: [String: Any] = [:]
    ) -> [String: Any] {
        var attributes: [String: Any] = [
            "root_identity": objectIdentity(rootView),
            "window_identity": objectIdentity(window),
            "root_bounds": NSCoder.string(for: rootView.bounds),
            "root_frame": NSCoder.string(for: rootView.frame),
            "parent_bounds": rootView.superview.map {
                NSCoder.string(for: $0.bounds)
            } ?? "missing",
            "window_bounds": NSCoder.string(for: window.bounds),
            "attached_to_expected_window": rootView.window === window,
            "root_hidden": rootView.isHidden,
            "root_alpha": Double(rootView.alpha),
        ]
        attributes.merge(additional) { _, newValue in newValue }
        return attributes
    }

    func configureIosRuntime(
        _ arguments: Any?,
        result: @escaping FlutterResult
    ) {
        guard let configuration = arguments as? [String: Any],
              let appAttachEnabled = configuration["appAttachEnabled"] as? Bool,
              let diagnosticsEnabled = configuration["diagnosticsEnabled"] as? Bool,
              let diagnosticSessionId = configuration["diagnosticSessionId"] as? String,
              !diagnosticSessionId.isEmpty else {
            result(false)
            return
        }

        self.diagnosticsEnabled = diagnosticsEnabled
        self.diagnosticSessionId = diagnosticSessionId
        isAppAttachEnabled = appAttachEnabled
        rootViewResolver.setAppAttachEnabled(appAttachEnabled)
        emitDiagnostic(
            event: "runtime_configuration_applied",
            status: "success",
            attributes: [
                "app_attach_enabled": appAttachEnabled,
                "diagnostics_enabled": diagnosticsEnabled,
            ]
        )

        if appAttachEnabled {
            requestAppAttach()
        } else {
            let didResolve = updateFlutterProtectionTargetIfNeeded()
            emitDiagnostic(
                event: "scene_discovery",
                status: didResolve ? "success" : "failure"
            )
        }
        result(true)
    }

    func requestAppAttach() {
        guard isAppAttachEnabled else { return }
        emitDiagnostic(event: "app_attach_requested", status: "started")
        NotificationCenter.default.post(
            name: Self.appAttachRequestNotification,
            object: nil
        )
    }

    func observeSceneLifecycle() {
        let notifications: [(Notification.Name, String)] = [
            (UIScene.didActivateNotification, "scene_did_activate"),
            (UIScene.willDeactivateNotification, "scene_will_deactivate"),
            (UIScene.didDisconnectNotification, "scene_did_disconnect"),
        ]
        for (name, event) in notifications {
            let observer = NotificationCenter.default.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                guard let self else { return }
                let scene = notification.object as? UIWindowScene
                self.emitDiagnostic(
                    event: event,
                    status: "observed",
                    attributes: [
                        "activation_state": scene.map {
                            self.sceneActivationState($0.activationState)
                        } ?? "unknown",
                        "window_count": scene?.windows.count ?? 0,
                    ]
                )
                if name == UIScene.didActivateNotification,
                   self.isAppAttachEnabled {
                    self.requestAppAttach()
                }
            }
            sceneLifecycleObservers.append(observer)
        }
    }

    func emitDiagnostic(
        event: String,
        status: String,
        attributes: [String: Any] = [:]
    ) {
        if _isDebugAssertConfiguration() {
            print(
                "[IOS_BLACK_SCREEN][native] event=\(event) status=\(status) "
                    + "attributes=\(attributes)"
            )
        }
        guard diagnosticsEnabled else { return }
        Self.channel?.invokeMethod(
            "onDiagnosticEvent",
            arguments: [
                "source": "native_ios",
                "event": event,
                "status": status,
                "attributes": attributes,
            ]
        )
    }

    func captureRenderingSnapshot(trigger: String) {
        let target = rootViewResolver.resolveTarget()
        let window = target?.window
        let rootView = target?.rootView
        let windowScene = window?.windowScene
        let presentedController = window?.rootViewController?.presentedViewController
        let foundSecureTextFields: [UITextField]
        if let window {
            foundSecureTextFields = findSecureTextFields(in: window)
        } else {
            foundSecureTextFields = []
        }
        let screenCaptured: Bool
        if #available(iOS 13.0, *) {
            screenCaptured = windowScene?.screen.isCaptured ?? UIScreen.main.isCaptured
        } else {
            screenCaptured = UIScreen.main.isCaptured
        }

        var attributes: [String: Any] = [:]
        attributes["trigger"] = trigger
        attributes["application_state"] = applicationState(
            UIApplication.shared.applicationState
        )
        attributes["scene_activation_state"] = windowScene.map {
            sceneActivationState($0.activationState)
        } ?? "missing"
        attributes["scene_window_count"] = windowScene?.windows.count ?? 0
        attributes["window_is_key"] = window?.isKeyWindow ?? false
        attributes["window_hidden"] = window?.isHidden ?? true
        attributes["window_alpha"] = Double(window?.alpha ?? 0)
        attributes["window_level"] = Double(window?.windowLevel.rawValue ?? 0)
        attributes["window_subview_count"] = window?.subviews.count ?? 0
        attributes["root_controller"] = typeName(window?.rootViewController)
        attributes["root_controller_identity"] = objectIdentity(
            window?.rootViewController
        )
        attributes["window_identity"] = objectIdentity(window)
        attributes["presented_controller"] = typeName(
            presentedController,
            missing: "none"
        )
        attributes["root_attached_to_window"] = rootView?.window === window
        attributes["root_identity"] = objectIdentity(rootView)
        attributes["root_hidden"] = rootView?.isHidden ?? true
        attributes["root_alpha"] = Double(rootView?.alpha ?? 0)
        attributes["root_width"] = Double(rootView?.bounds.width ?? 0)
        attributes["root_height"] = Double(rootView?.bounds.height ?? 0)
        attributes["root_frame_width"] = Double(rootView?.frame.width ?? 0)
        attributes["root_frame_height"] = Double(rootView?.frame.height ?? 0)
        attributes["root_frame_x"] = Double(rootView?.frame.origin.x ?? 0)
        attributes["root_frame_y"] = Double(rootView?.frame.origin.y ?? 0)
        attributes["root_superview_width"] = Double(
            rootView?.superview?.bounds.width ?? 0
        )
        attributes["root_superview_height"] = Double(
            rootView?.superview?.bounds.height ?? 0
        )
        attributes["root_subview_count"] = rootView?.subviews.count ?? 0
        attributes["root_constraint_count"] = rootView?.constraints.count ?? 0
        attributes["root_superview_constraint_count"] =
            rootView?.superview?.constraints.count ?? 0
        attributes["root_translates_autoresizing_mask"] =
            rootView?.translatesAutoresizingMaskIntoConstraints ?? false
        attributes["root_autoresizing_mask"] = rootView.map {
            String(describing: $0.autoresizingMask)
        } ?? "missing"
        attributes["root_superview"] = typeName(
            rootView?.superview,
            missing: "none"
        )
        attributes["root_ancestor_chain"] = rootView.map {
            viewAncestorChain(from: $0)
        } ?? "missing"
        attributes["root_layer_chain"] = rootView.map {
            layerAncestorChain(from: $0.layer)
        } ?? "missing"
        attributes["secure_text_field_count"] = foundSecureTextFields.count
        attributes["secure_text_fields"] = foundSecureTextFields.prefix(4).map {
            secureTextFieldSummary($0)
        }.joined(separator: " | ")
        attributes["window_inventory"] = windowScene.map {
            windowInventory($0)
        } ?? "missing"
        attributes["protected_root_matches"] = protectedRootView === rootView
        attributes["screenshot_protection_enabled"] = isPreventScreenshotEnabled
        attributes["screenshot_protection_suspended"] = isScreenshotProtectionSuspended
        attributes["screen_captured"] = screenCaptured

        emitDiagnostic(
            event: "rendering_snapshot",
            status: target == nil ? "flutter_root_missing" : "observed",
            attributes: attributes
        )
    }

    func typeName(_ value: AnyObject?, missing: String = "missing") -> String {
        value.map { String(describing: type(of: $0)) } ?? missing
    }

    func objectIdentity(_ value: AnyObject?) -> String {
        guard let value else { return "none" }
        return String(describing: ObjectIdentifier(value))
    }

    func findSecureTextFields(in root: UIView) -> [UITextField] {
        var fields: [UITextField] = []
        func visit(_ view: UIView) {
            if let textField = view as? UITextField,
               textField.isSecureTextEntry {
                fields.append(textField)
            }
            for child in view.subviews {
                visit(child)
            }
        }
        visit(root)
        return fields
    }

    func secureTextFieldSummary(_ field: UITextField) -> String {
        let parent = field.superview.map {
            String(describing: type(of: $0))
        } ?? "none"
        return "hidden=\(field.isHidden),alpha=\(field.alpha),parent=\(parent),"
            + "children=\(field.subviews.count),window=\(field.window != nil)"
    }

    func viewAncestorChain(from view: UIView) -> String {
        var values: [String] = []
        var current: UIView? = view
        while let item = current, values.count < 8 {
            values.append(
                "\(String(describing: type(of: item)))"
                    + "(hidden=\(item.isHidden),alpha=\(item.alpha))"
            )
            current = item.superview
        }
        return values.joined(separator: " > ")
    }

    func layerAncestorChain(from layer: CALayer) -> String {
        var values: [String] = []
        var current: CALayer? = layer
        while let item = current, values.count < 8 {
            values.append(
                "\(String(describing: type(of: item)))"
                    + "(hidden=\(item.isHidden),opacity=\(item.opacity))"
            )
            current = item.superlayer
        }
        return values.joined(separator: " > ")
    }

    func windowInventory(_ scene: UIWindowScene) -> String {
        scene.windows.prefix(6).enumerated().map { index, item in
            let root = item.rootViewController.map {
                String(describing: type(of: $0))
            } ?? "none"
            let presented = item.rootViewController?.presentedViewController.map {
                String(describing: type(of: $0))
            } ?? "none"
            return "#\(index):key=\(item.isKeyWindow),hidden=\(item.isHidden),"
                + "alpha=\(item.alpha),level=\(item.windowLevel.rawValue),"
                + "root=\(root),presented=\(presented)"
        }.joined(separator: " | ")
    }

    func sceneActivationState(
        _ state: UIScene.ActivationState
    ) -> String {
        switch state {
        case .unattached:
            return "unattached"
        case .foregroundActive:
            return "foreground_active"
        case .foregroundInactive:
            return "foreground_inactive"
        case .background:
            return "background"
        @unknown default:
            return "unknown"
        }
    }

    func applicationState(_ state: UIApplication.State) -> String {
        switch state {
        case .active:
            return "active"
        case .inactive:
            return "inactive"
        case .background:
            return "background"
        @unknown default:
            return "unknown"
        }
    }

    func applyDataLeakageProtection() {
        updateFlutterWindowIfNeeded()
        clearDataLeakageProtection()
        switch protectMode {
        case .blur:
            protectKit.enabledBlurScreen()
        case let .image(name):
            protectKit.enabledImageScreen(named: name)
        case let .color(hex):
            protectKit.enabledColorScreen(hexColor: hex)
        case .none:
            break
        }
    }

    func clearDataLeakageProtection() {
        protectKit.disableBlurScreen()
        protectKit.disableImageScreen()
        protectKit.disableColorScreen()
    }

    func setDataLeakageProtectMode(_ mode: ScreenProtectorMode) {
        protectMode = mode
        if UIApplication.shared.applicationState != .active {
            applyDataLeakageProtection()
        } else {
            clearDataLeakageProtection()
        }
    }

}
