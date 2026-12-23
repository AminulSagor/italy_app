import Flutter
import UIKit

/// Covers sensitive Flutter content for app-switcher snapshots and while iOS
/// reports that the display is being captured. It never moves, wraps, hides,
/// or resizes Flutter's native view hierarchy.
final class SensitiveContentPrivacyShield {
  static let shared = SensitiveContentPrivacyShield()

  private final class WeakWindow {
    weak var value: UIWindow?

    init(_ value: UIWindow) {
      self.value = value
    }
  }

  private var sensitiveContent = false
  private var windows: [ObjectIdentifier: WeakWindow] = [:]
  private var inactiveWindows = Set<ObjectIdentifier>()
  private var overlays: [ObjectIdentifier: UIView] = [:]
  private var captureObserver: NSObjectProtocol?

  private init() {
    captureObserver = NotificationCenter.default.addObserver(
      forName: UIScreen.capturedDidChangeNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.refreshAllWindows()
    }
  }

  deinit {
    if let captureObserver {
      NotificationCenter.default.removeObserver(captureObserver)
    }
  }

  func setSensitiveContent(_ sensitive: Bool) {
    performOnMain { [weak self] in
      guard let self else { return }
      sensitiveContent = sensitive
      refreshAllWindows()
    }
  }

  func register(window: UIWindow) {
    performOnMain { [weak self, weak window] in
      guard let self, let window else { return }
      let identifier = ObjectIdentifier(window)
      windows[identifier] = WeakWindow(window)
      refresh(window: window)
    }
  }

  func sceneWillResignActive(window: UIWindow?) {
    performOnMain { [weak self, weak window] in
      guard let self, let window else { return }
      let identifier = ObjectIdentifier(window)
      windows[identifier] = WeakWindow(window)
      inactiveWindows.insert(identifier)
      refresh(window: window)
    }
  }

  func sceneDidBecomeActive(window: UIWindow?) {
    performOnMain { [weak self, weak window] in
      guard let self, let window else { return }
      inactiveWindows.remove(ObjectIdentifier(window))
      refresh(window: window)
    }
  }

  func unregister(window: UIWindow?) {
    performOnMain { [weak self, weak window] in
      guard let self, let window else { return }
      let identifier = ObjectIdentifier(window)
      overlays.removeValue(forKey: identifier)?.removeFromSuperview()
      inactiveWindows.remove(identifier)
      windows.removeValue(forKey: identifier)
    }
  }

  private func performOnMain(_ work: @escaping () -> Void) {
    if Thread.isMainThread {
      work()
    } else {
      DispatchQueue.main.async(execute: work)
    }
  }

  private func refreshAllWindows() {
    var staleIdentifiers: [ObjectIdentifier] = []
    for (identifier, weakWindow) in windows {
      guard let window = weakWindow.value else {
        staleIdentifiers.append(identifier)
        continue
      }
      refresh(window: window)
    }
    for identifier in staleIdentifiers {
      overlays.removeValue(forKey: identifier)?.removeFromSuperview()
      inactiveWindows.remove(identifier)
      windows.removeValue(forKey: identifier)
    }
  }

  private func refresh(window: UIWindow) {
    let identifier = ObjectIdentifier(window)
    let isCaptured = window.windowScene?.screen.isCaptured ?? window.screen.isCaptured
    let shouldCover = sensitiveContent
      && (inactiveWindows.contains(identifier) || isCaptured)

    if shouldCover {
      let overlay = overlays[identifier] ?? makeOverlay()
      overlays[identifier] = overlay
      if overlay.superview !== window {
        overlay.removeFromSuperview()
        overlay.frame = window.bounds
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(overlay)
      }
      overlay.isHidden = false
      window.bringSubviewToFront(overlay)
      window.layoutIfNeeded()
    } else {
      overlays.removeValue(forKey: identifier)?.removeFromSuperview()
    }
  }

  private func makeOverlay() -> UIView {
    let container = UIView(frame: .zero)
    container.accessibilityIdentifier = "ios_sensitive_content_privacy_shield"
    container.isUserInteractionEnabled = false
    container.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.72)

    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    blur.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(blur)

    let icon = UIImageView(image: UIImage(systemName: "eye.slash.fill"))
    icon.translatesAutoresizingMaskIntoConstraints = false
    icon.tintColor = .secondaryLabel
    icon.contentMode = .scaleAspectFit

    let label = UILabel()
    label.translatesAutoresizingMaskIntoConstraints = false
    label.text = "Content protected"
    label.textColor = .secondaryLabel
    label.font = .preferredFont(forTextStyle: .headline)
    label.textAlignment = .center

    let stack = UIStackView(arrangedSubviews: [icon, label])
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 12
    blur.contentView.addSubview(stack)

    NSLayoutConstraint.activate([
      blur.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      blur.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      blur.topAnchor.constraint(equalTo: container.topAnchor),
      blur.bottomAnchor.constraint(equalTo: container.bottomAnchor),
      icon.widthAnchor.constraint(equalToConstant: 42),
      icon.heightAnchor.constraint(equalToConstant: 42),
      stack.centerXAnchor.constraint(equalTo: blur.contentView.centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: blur.contentView.centerYAnchor),
    ])
    return container
  }
}

/// Logs the UIKit/Flutter surface lifecycle without changing rendering state.
/// Geometry is emitted only when it changes, keeping manual-test logs focused.
final class DiagnosticFlutterViewController: FlutterViewController {
  private var lastLoggedGeometry = ""

  override func viewDidLoad() {
    super.viewDidLoad()
    logSurface(event: "view_did_load", force: true)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    logSurface(event: "view_will_appear", force: true)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    logSurface(event: "view_did_appear", force: true)
  }

  override func viewWillDisappear(_ animated: Bool) {
    logSurface(event: "view_will_disappear", force: true)
    super.viewWillDisappear(animated)
  }

  override func viewDidDisappear(_ animated: Bool) {
    logSurface(event: "view_did_disappear", force: true)
    super.viewDidDisappear(animated)
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    logSurface(event: "view_did_layout_subviews")
  }

  func logSurface(event: String, force: Bool = false) {
    guard isViewLoaded else {
      NSLog(
        "[IOS_BLACK_SCREEN][flutter_controller] event=%@ controller_id=%@ view_loaded=false",
        event,
        objectIdentity(self)
      )
      return
    }

    let rootView = view!
    let geometry = [
      NSCoder.string(for: rootView.frame),
      NSCoder.string(for: rootView.bounds),
      NSCoder.string(for: rootView.layer.frame),
      objectIdentity(rootView.window),
      objectIdentity(rootView.superview),
      String(rootView.isHidden),
      String(describing: rootView.alpha),
    ].joined(separator: "|")
    guard force || geometry != lastLoggedGeometry else { return }
    lastLoggedGeometry = geometry

    NSLog(
      "[IOS_BLACK_SCREEN][flutter_controller] event=%@ controller_id=%@ view_id=%@ window_id=%@ superview=%@ superview_id=%@ frame=%@ bounds=%@ layer_frame=%@ hidden=%@ alpha=%.3f attached=%@ subviews=%ld constraints=%ld presented=%@ presenting=%@",
      event,
      objectIdentity(self),
      objectIdentity(rootView),
      objectIdentity(rootView.window),
      rootView.superview.map { String(describing: type(of: $0)) } ?? "none",
      objectIdentity(rootView.superview),
      NSCoder.string(for: rootView.frame),
      NSCoder.string(for: rootView.bounds),
      NSCoder.string(for: rootView.layer.frame),
      String(rootView.isHidden),
      Double(rootView.alpha),
      String(rootView.window != nil),
      rootView.subviews.count,
      rootView.constraints.count,
      presentedViewController.map { String(describing: type(of: $0)) } ?? "none",
      presentingViewController.map { String(describing: type(of: $0)) } ?? "none"
    )
  }

  private func objectIdentity(_ value: AnyObject?) -> String {
    guard let value else { return "none" }
    return String(describing: ObjectIdentifier(value))
  }
}

class SceneDelegate: FlutterSceneDelegate {
  private static let appAttachRequestNotification = Notification.Name(
    "com.italirpothe.requestFlutterRootViewAttach"
  )
  private static let flutterRootViewDidAttachNotification = Notification.Name(
    "com.italirpothe.flutterRootViewDidAttach"
  )
  private static let flutterRootControllerRepairRequestNotification = Notification.Name(
    "com.italirpothe.requestFlutterRootControllerRepair"
  )
  private var appAttachRequestObserver: NSObjectProtocol?
  private var flutterRootControllerRepairObserver: NSObjectProtocol?

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    installAppAttachRequestObserver()
    installFlutterRootControllerRepairObserver()

    guard
      let windowScene = scene as? UIWindowScene,
      let appDelegate = UIApplication.shared.delegate as? AppDelegate
    else {
      return
    }

    guard let flutterEngine = appDelegate.flutterEngine else {
      let unavailableController = UIViewController()
      unavailableController.view.backgroundColor = .systemBackground

      let messageLabel = UILabel()
      messageLabel.translatesAutoresizingMaskIntoConstraints = false
      messageLabel.numberOfLines = 0
      messageLabel.textAlignment = .center
      messageLabel.text =
        "This Debug build must be launched from Xcode or Flutter. "
        + "Use a Profile or Release build for lock-screen call testing."
      unavailableController.view.addSubview(messageLabel)
      NSLayoutConstraint.activate([
        messageLabel.leadingAnchor.constraint(
          greaterThanOrEqualTo: unavailableController.view.leadingAnchor,
          constant: 32
        ),
        messageLabel.trailingAnchor.constraint(
          lessThanOrEqualTo: unavailableController.view.trailingAnchor,
          constant: -32
        ),
        messageLabel.centerXAnchor.constraint(
          equalTo: unavailableController.view.centerXAnchor
        ),
        messageLabel.centerYAnchor.constraint(
          equalTo: unavailableController.view.centerYAnchor
        ),
      ])

      let appWindow = UIWindow(windowScene: windowScene)
      appWindow.rootViewController = unavailableController
      window = appWindow
      appWindow.makeKeyAndVisible()
      return
    }

    let flutterViewController = DiagnosticFlutterViewController(
      engine: flutterEngine,
      nibName: nil,
      bundle: nil
    )
    flutterViewController.loadDefaultSplashScreenView()

    let appWindow = UIWindow(windowScene: windowScene)
    appWindow.rootViewController = flutterViewController
    window = appWindow
    appWindow.makeKeyAndVisible()
    SensitiveContentPrivacyShield.shared.register(window: appWindow)

    super.scene(
      scene,
      willConnectTo: session,
      options: connectionOptions
    )
  }

  override func sceneDidDisconnect(_ scene: UIScene) {
    SensitiveContentPrivacyShield.shared.unregister(window: window)
    if let appAttachRequestObserver {
      NotificationCenter.default.removeObserver(appAttachRequestObserver)
      self.appAttachRequestObserver = nil
    }
    if let flutterRootControllerRepairObserver {
      NotificationCenter.default.removeObserver(flutterRootControllerRepairObserver)
      self.flutterRootControllerRepairObserver = nil
    }
    if
      let appDelegate = UIApplication.shared.delegate as? AppDelegate,
      let flutterEngine = appDelegate.flutterEngine
    {
      // The engine remains headless for CallKit, but it must not retain a
      // controller belonging to a discarded iOS scene.
      flutterEngine.viewController = nil
    }
    super.sceneDidDisconnect(scene)
  }

  override func sceneWillResignActive(_ scene: UIScene) {
    SensitiveContentPrivacyShield.shared.sceneWillResignActive(window: window)
    super.sceneWillResignActive(scene)
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    SensitiveContentPrivacyShield.shared.sceneDidBecomeActive(window: window)
  }

  private func installAppAttachRequestObserver() {
    guard appAttachRequestObserver == nil else { return }
    appAttachRequestObserver = NotificationCenter.default.addObserver(
      forName: Self.appAttachRequestNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.publishFlutterRootViewAttachment()
    }
  }

  private func installFlutterRootControllerRepairObserver() {
    guard flutterRootControllerRepairObserver == nil else { return }
    flutterRootControllerRepairObserver = NotificationCenter.default.addObserver(
      forName: Self.flutterRootControllerRepairRequestNotification,
      object: nil,
      queue: .main
    ) { [weak self] notification in
      self?.repairFlutterRootController(notification)
    }
  }

  /// A rewarded-ad presentation can leave the old FlutterView permanently at
  /// zero size after ScreenProtectorKit has temporarily unwrapped it. Reusing
  /// the running engine preserves Dart navigation and application state while
  /// replacing only the damaged UIKit surface/controller pair.
  private func repairFlutterRootController(_ notification: Notification) {
    guard
      let appWindow = window,
      let appDelegate = UIApplication.shared.delegate as? AppDelegate,
      let flutterEngine = appDelegate.flutterEngine,
      appWindow.windowScene?.activationState != .unattached
    else {
      NSLog("[IOS_BLACK_SCREEN][scene_delegate] event=controller_repair status=unavailable")
      return
    }

    let oldController = appWindow.rootViewController
    let oldView = oldController?.viewIfLoaded
    let reason = notification.userInfo?["reason"] as? String ?? "unknown"
    NSLog(
      "[IOS_BLACK_SCREEN][scene_delegate] event=controller_repair status=started reason=%@ old_controller=%@ old_controller_id=%@ old_view_id=%@ old_bounds=%@ window_bounds=%@",
      reason,
      oldController.map { String(describing: type(of: $0)) } ?? "none",
      objectIdentity(oldController),
      objectIdentity(oldView),
      oldView.map { NSCoder.string(for: $0.bounds) } ?? "missing",
      NSCoder.string(for: appWindow.bounds)
    )

    flutterEngine.viewController = nil
    let replacementController = DiagnosticFlutterViewController(
      engine: flutterEngine,
      nibName: nil,
      bundle: nil
    )
    replacementController.view.frame = appWindow.bounds
    replacementController.view.autoresizingMask = [
      .flexibleWidth,
      .flexibleHeight,
    ]
    replacementController.view.isHidden = false
    replacementController.view.alpha = 1

    UIView.performWithoutAnimation {
      appWindow.rootViewController = replacementController
      appWindow.makeKeyAndVisible()
      replacementController.view.setNeedsLayout()
      replacementController.view.layoutIfNeeded()
      appWindow.setNeedsLayout()
      appWindow.layoutIfNeeded()
    }

    publishFlutterRootViewAttachment()
    replacementController.logSurface(
      event: "controller_repair_immediate",
      force: true
    )
    for (delay, event) in [
      (0.05, "controller_repair_after_50ms"),
      (0.25, "controller_repair_after_250ms"),
      (1.0, "controller_repair_after_1s"),
    ] {
      DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
        replacementController.logSurface(event: event, force: true)
      }
    }
    NSLog(
      "[IOS_BLACK_SCREEN][scene_delegate] event=controller_repair status=completed new_controller_id=%@ new_view_id=%@ new_bounds=%@ attached=%@ engine_controller_matches=%@",
      objectIdentity(replacementController),
      objectIdentity(replacementController.view),
      NSCoder.string(for: replacementController.view.bounds),
      String(replacementController.view.window === appWindow),
      String(flutterEngine.viewController === replacementController)
    )
  }

  private func objectIdentity(_ value: AnyObject?) -> String {
    guard let value else { return "none" }
    return String(describing: ObjectIdentifier(value))
  }

  private func publishFlutterRootViewAttachment() {
    guard
      let appWindow = window,
      let flutterViewController = appWindow.rootViewController
        as? FlutterViewController,
      appWindow.windowScene?.activationState != .unattached
    else {
      return
    }

    NotificationCenter.default.post(
      name: Self.flutterRootViewDidAttachNotification,
      object: appWindow,
      userInfo: ["rootView": flutterViewController.view as Any]
    )
  }
}
