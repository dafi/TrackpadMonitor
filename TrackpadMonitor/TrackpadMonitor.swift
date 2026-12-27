//
//  TrackpadMonitor.swift
//  TrackpadMonitor
//

import Foundation
import IOKit
import UserNotifications

let serviceClass = "AppleDeviceManagementHIDEventService"
let port = IONotificationPortCreate(kIOMainPortDefault)
var interests: [UInt64: io_object_t] = [:]
let notificationID = "charging"
/// Nil until the first check, so that a notification left by a previous run is removed
var wasCharging: Bool?
var refreshTimer: Timer?

func prop(_ service: io_service_t, _ key: String) -> Any? {
    IORegistryEntryCreateCFProperty(
        service,
        key as CFString,
        kCFAllocatorDefault,
        0
    )?
        .takeRetainedValue()
}

func isCharging(_ service: io_service_t) -> Bool {
    guard let name = prop(service, "Product") as? String,
          name.localizedCaseInsensitiveContains("trackpad"),
          !name.contains("Internal"),
          (prop(service, "Built-In") as? Bool) != true else {
        return false
    }

    // Connected to the Mac by cable, or over Bluetooth while powered
    return (prop(service, "Transport") as? String) == "USB"
        || (prop(service, "BatteryStatusFlags") as? Int) == 3
}

func check() {
    var itr: io_iterator_t = 0
    guard IOServiceGetMatchingServices(
        kIOMainPortDefault,
        IOServiceMatching(serviceClass),
        &itr
    ) == KERN_SUCCESS else {
        return
    }

    defer { IOObjectRelease(itr) }
    var charging = false
    var batteryPercent: Int?
    while case let service = IOIteratorNext(itr), service != 0 {
        if isCharging(service) {
            charging = true
            batteryPercent = prop(service, "BatteryPercent") as? Int
        }
        IOObjectRelease(service)
    }
    if charging != wasCharging {
        if charging {
            showNotification()
        } else {
            removeNotification()
        }
    }
    wasCharging = charging

    // Always called on the main queue
    MainActor.assumeIsolated {
        StatusItemController.shared.update(isCharging: charging, batteryPercent: batteryPercent)
    }
}

func showNotification() {
    let notificationContent = UNMutableNotificationContent()
    notificationContent.title = "Magic Trackpad"
    notificationContent.body = NSLocalizedString(
        "The Magic Trackpad is charging.",
        comment: "Notification body shown when the trackpad starts charging"
    )
    notificationContent.sound = UNNotificationSound(named: UNNotificationSoundName("Charging.aiff"))
    UNUserNotificationCenter.current().add(
        UNNotificationRequest(
            identifier: notificationID,
            content: notificationContent,
            trigger: nil
        )
    )
}

/// macOS shows delivered notifications again at login, even if they are no longer valid
func removeNotification() {
    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [notificationID])
}

// Properties may be updated with a slight delay after an event
func checkSoon() {
    for delay in [0.0, 2, 10] {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { check() }
    }
}

func added(_: UnsafeMutableRawPointer?, _ itr: io_iterator_t) {
    while case let service = IOIteratorNext(itr), service != 0 {
        var serviceID: UInt64 = 0
        IORegistryEntryGetRegistryEntryID(service, &serviceID)
        var note: io_object_t = 0
        IOServiceAddInterestNotification(port, service, kIOGeneralInterest, { _, _, _, _ in check() }, nil, &note)
        interests[serviceID] = note
        IOObjectRelease(service)
    }
    checkSoon()
}

func removed(_: UnsafeMutableRawPointer?, _ itr: io_iterator_t) {
    while case let service = IOIteratorNext(itr), service != 0 {
        var serviceID: UInt64 = 0
        IORegistryEntryGetRegistryEntryID(service, &serviceID)
        if let note = interests.removeValue(forKey: serviceID) {
            IOObjectRelease(note)
        }
        IOObjectRelease(service)
    }
    checkSoon()
}

func watch() {
    IONotificationPortSetDispatchQueue(port, .main)
    var addedIterator: io_iterator_t = 0
    var removedIterator: io_iterator_t = 0
    IOServiceAddMatchingNotification(
        port,
        kIOFirstMatchNotification,
        IOServiceMatching(serviceClass),
        added,
        nil,
        &addedIterator
    )
    added(nil, addedIterator)
    IOServiceAddMatchingNotification(
        port,
        kIOTerminatedNotification,
        IOServiceMatching(serviceClass),
        removed,
        nil,
        &removedIterator
    )
    removed(nil, removedIterator)

    // Battery level changes may not send any IOKit notification
    let timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in check() }
    timer.tolerance = 10
    refreshTimer = timer
}
