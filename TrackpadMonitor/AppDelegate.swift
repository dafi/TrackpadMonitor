//
//  AppDelegate.swift
//  TrackpadMonitor
//
//  Created by davide ficano on 26/12/26.
//

import Cocoa
import ServiceManagement
import UserNotifications

@main
class AppDelegate:
    NSObject,
    NSApplicationDelegate,
    UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching(_: Notification) {
        registerLoginItem()
        UNUserNotificationCenter.current().delegate = self
        // The completion handler runs on a background queue
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { @Sendable _, _ in
            DispatchQueue.main.async {
                watch()
            }
        }
    }

    // The trackpad may be unplugged while the Mac is off
    func applicationWillTerminate(_: Notification) {
        removeNotification()
    }

    func applicationSupportsSecureRestorableState(_: NSApplication) -> Bool {
        true
    }

    // Without this, macOS drops the sound when the app is active
    nonisolated func userNotificationCenter(
        _: UNUserNotificationCenter,
        willPresent _: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }

    // Skipped in Debug builds to avoid registering the copy in DerivedData
    private func registerLoginItem() {
        #if !DEBUG
            guard SMAppService.mainApp.status != .enabled else {
                return
            }

            do {
                try SMAppService.mainApp.register()
            } catch {
                NSLog("Login item registration failed: \(error)")
            }
        #endif
    }
}
