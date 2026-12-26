<p align="center">
    <img src="https://visualdiffer.com/trackpad-monitor/icon.png"
        alt="TrackpadMonitor icon"
        height="130">
</p>

# TrackpadMonitor

A macOS background app that shows a notification when an external Magic Trackpad starts charging, and an icon in the menu bar while it charges. It has no window and no Dock icon.

Requires macOS 15 or later. Notifications are in English and Italian.

## Install

Create the local configuration files, then set your team in `Signing.local.xcconfig`:

```bash
./scripts/setup-local-env.sh
```

From the terminal, build the Release version, install it in `/Applications`, and launch it:

```bash
./scripts/build.sh
```

Run it again to update. Allow notifications at the first launch.

Or do it manually:

1. In Xcode, choose **Product → Archive**, then **Distribute App → Custom → Copy App**.
2. Copy `TrackpadMonitor.app` to `/Applications`.
3. Open it once and allow notifications.

The app then starts at every login. You can check it in **System Settings → General → Login Items**.

## Menu bar icon

A cable icon is visible only while the trackpad is charging. Click it to see the battery percentage.

## Keep the notification on screen

macOS lets only the user choose this: in **System Settings → Notifications → TrackpadMonitor**, set the alert style to **Persistent** (**Alerts** on older versions). Also make sure that sound is enabled there.

## Update or quit

While the trackpad is charging, choose **Quit TrackpadMonitor** from the menu bar icon. Otherwise, quit the app from the terminal:

```bash
pkill -x TrackpadMonitor
```

To update, quit the app, replace it in `/Applications`, and open it again.

## Development

- Quit the installed copy before running from Xcode, or you will get duplicate notifications.
- Debug builds do not register as a login item.
- Debug builds use their own bundle ID (`com.visualdiffer.TrackpadMonitor.debug`) and appear as **TrackpadMonitor Debug**, so they have separate notification settings.
- `TrackpadMonitor.swift` detects charging through IOKit and sends the notification.
- `StatusItemController.swift` manages the menu bar icon.
- `AppDelegate.swift` handles startup, notification permission, and login registration.
- `Localizable.xcstrings` contains the translations. Use `NSLocalizedString` for new strings.
- App Sandbox is disabled.
- `AppConfig.xcconfig` contains the target settings, including the bundle IDs. Signing and version live in `Signing.local.xcconfig` and `Versions.local.xcconfig`, which are not committed.
