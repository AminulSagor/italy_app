//
//  FlutterRootViewResolver.swift
//  
//
//  Created by INTENIQUETIC on 18/1/2569 BE.
//

import Flutter
import UIKit
import ScreenProtectorKit

final class FlutterRootViewResolver: ScreenProtectorRootViewResolving {
    private weak var appAttachedRootView: UIView?
    private weak var appAttachedWindow: UIWindow?
    private var appAttachEnabled = false

    func setAppAttachEnabled(_ enabled: Bool) {
        appAttachEnabled = enabled
        if !enabled {
            appAttachedRootView = nil
            appAttachedWindow = nil
        }
    }

    func updateAppAttached(rootView: UIView, window: UIWindow) {
        guard appAttachEnabled else { return }
        appAttachedRootView = rootView
        appAttachedWindow = window
    }

    func resolveTarget() -> (rootView: UIView, window: UIWindow)? {
        guard Thread.isMainThread else {
            log("resolveFlutterRootView: called off main thread")
            return nil
        }

        if appAttachEnabled,
           let appAttachedRootView,
           let appAttachedWindow,
           isUsableFlutterWindow(
               appAttachedWindow,
               rootView: appAttachedRootView
           ) {
            return (appAttachedRootView, appAttachedWindow)
        }

        let windowScenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .filter {
                $0.activationState == .foregroundActive ||
                    $0.activationState == .foregroundInactive
            }
            .sorted {
                $0.activationState == .foregroundActive &&
                    $1.activationState != .foregroundActive
            }

        for windowScene in windowScenes {
            if let window = windowScene.windows.first(where: isFlutterWindow),
               let flutterViewController = window.rootViewController as? FlutterViewController,
               let rootView = flutterViewController.view {
                return (rootView, window)
            }
        }

        log("resolveFlutterRootView: FlutterViewController not found")
        return nil
    }

    func resolveRootView() -> UIView? {
        resolveTarget()?.rootView
    }

    private func isFlutterWindow(_ window: UIWindow) -> Bool {
        !window.isHidden && window.rootViewController is FlutterViewController
    }

    private func isUsableFlutterWindow(
        _ window: UIWindow,
        rootView: UIView
    ) -> Bool {
        guard let flutterViewController = window.rootViewController as? FlutterViewController,
              let controllerRootView = flutterViewController.view,
              controllerRootView === rootView,
              (rootView.window == nil || rootView.window === window) else {
            return false
        }

        guard let windowScene = window.windowScene else {
            return true
        }

        return windowScene.activationState == .foregroundActive ||
            windowScene.activationState == .foregroundInactive
    }
    
    private func log(_ message: String) {
        //print("[FlutterRootViewResolver]: \(message)")
    }
}
