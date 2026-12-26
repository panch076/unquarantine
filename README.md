# Unquarantine

A small macOS app that clears the quarantine flag from other apps. Drag an app onto its icon and it runs the equivalent of:

```sh
xattr -dr com.apple.quarantine /path/to/Some.app
```

It then confirms the result and quits. Double-click it to choose apps from a list instead.

> **Only use this on apps you trust.** Removing the flag skips the Gatekeeper check macOS makes the first time a downloaded app is opened.

## Install

Download the zip from the [latest release](https://github.com/panch076/unquarantine/releases/latest), unzip it, and move `Unquarantine.app` to Applications. On Apple silicon it needs macOS 26.7 or later.

The app is not notarized by Apple, so macOS blocks it the first time. Try to open it once, then go to **System Settings > Privacy & Security** and click **Open Anyway**.

### Build it yourself

Requires the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/panch076/unquarantine.git
cd unquarantine
./build.sh
ditto Unquarantine.app /Applications/Unquarantine.app
```

If you keep it in the Dock, you may need to hold ⌘ while dropping an app on it.

## Admin rights and Touch ID

Most apps you installed yourself need no extra rights. For files that are read-only or owned by another user, Unquarantine asks for an administrator:

- With Touch ID if it is enabled for `sudo` (a `pam_tid.so` line in `/etc/pam.d/sudo_local`).
- With the standard password dialog otherwise, or if Touch ID is declined.

If macOS blocks the change, allow Unquarantine in **System Settings > Privacy & Security > App Management**.

## Files

- `Unquarantine.applescript`: the app
- `icon.swift`: draws the icon
- `build.sh`: builds and ad hoc signs `Unquarantine.app`

Built and tested on macOS 26.

## License

[MIT](LICENSE)
