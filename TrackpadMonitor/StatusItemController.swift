//
//  StatusItemController.swift
//  TrackpadMonitor
//

import Cocoa

/// Shows an icon in the menu bar, only while the trackpad is charging
@MainActor
final class StatusItemController {
    static let shared = StatusItemController()

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let batteryMenuItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")

    private init() {
        let menu = NSMenu()
        menu.addItem(batteryMenuItem)
        menu.addItem(.separator())
        menu.addItem(
            withTitle: NSLocalizedString(
                "Quit TrackpadMonitor",
                comment: "Menu bar item that quits the app"
            ),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        statusItem.menu = menu
        statusItem.isVisible = false
    }

    func update(isCharging: Bool, batteryPercent: Int?) {
        guard isCharging else {
            statusItem.isVisible = false
            return
        }

        let configuration = NSImage.SymbolConfiguration(pointSize: 16, weight: .regular)
            .applying(NSImage.SymbolConfiguration(paletteColors: [.systemRed]))

        let description = description(batteryPercent: batteryPercent)
        let image = NSImage(
            systemSymbolName: "bolt.fill",
            accessibilityDescription: description
        )?
            .withSymbolConfiguration(configuration)
        image?.isTemplate = false
        statusItem.button?.image = image
        statusItem.button?.toolTip = description
        batteryMenuItem.title = description
        statusItem.isVisible = true
    }

    private func description(batteryPercent: Int?) -> String {
        // The level may be missing right after the connection
        guard let batteryPercent else {
            return NSLocalizedString(
                "The Magic Trackpad is charging.",
                comment: "Notification body shown when the trackpad starts charging"
            )
        }

        let format = NSLocalizedString(
            "Magic Trackpad: %@, charging",
            comment: "Menu bar battery level while charging, the argument is a percentage"
        )
        return String(format: format, (Double(batteryPercent) / 100).formatted(.percent))
    }
}
