<img src="Cisco%20Duo%20Desktop%20Icon.png" alt="Cisco Duo Desktop" width="128">

# Cisco Duo Desktop
![platform][platform-Jamf-shield] ![language][language-zshell-shield]

**macOS** scripts and configuration profile for use in **Jamf** that configure, uninstall, and grant privacy permissions to Cisco Duo Desktop.

---

## Overview

| File | Pre-Install Settings | Hides Health Checks | Uninstalls | Privacy Permissions | Logging |
|------|----------------------|---------------------|------------|---------------------|---------|
| Configure Cisco Duo Desktop.zsh | ✅ | ✅ | ❌ | ❌ | ✅ |
| Uninstall Cisco Duo Desktop.zsh | ❌ | ❌ | ✅ | ❌ | ✅ |
| PPPC - Cisco Duo Desktop.mobileconfig | ❌ | ❌ | ❌ | ✅ | ❌ |

---

## Table of Contents

- [What It Does](#what-it-does)
- [Where It Looks](#where-it-looks)
- [How It Works](#how-it-works)
- [Usage](#usage)
- [Notes for Developers](#notes-for-developers)

---

## What It Does

**Configure Cisco Duo Desktop.zsh**
- Stops Duo Desktop from opening right after it's installed
- Disables automatic updates
- Disables error and usage reporting
- Hides the Software Updates, System Password, Disk Encryption, and Firewall health check rows

**Uninstall Cisco Duo Desktop.zsh**
- Quits Duo Desktop and runs Duo's built-in uninstaller
- Removes leftover services, files, and the package receipt
- Confirms the app is gone

**PPPC - Cisco Duo Desktop.mobileconfig**
- Allows Duo Desktop to send Apple Events to System Events
- Allows Duo Desktop to use Bluetooth
- Grants Duo Desktop Full Disk Access

---

## Where It Looks

**Duo settings folder:**
```
/Library/Application Support/Duo/Duo Device Health
```

**System-level paths:**
- `/Library/Application Support/Duo/Duo Device Health/NoAutoLaunchAfterInstall`
- `/Library/Application Support/Duo/Duo Device Health/Config.plist`
- `/Library/Application Support/Duo/Duo Device Health/RowDisplayConfiguration.plist`
- `/Applications/Duo Desktop.app`
- `/Applications/Duo Desktop.app/Contents/Library/LaunchServices/com.duosecurity.UninstallDuoDeviceHealth`
- `/Library/LaunchDaemons/com.duosecurity.duoappupdater.plist`
- `/Library/LaunchDaemons/com.duosecurity.DuoDesktopService.plist`
- `/Library/LaunchDaemons/com.duosecurity.trustedpeermessagebroker.plist`
- `/Library/LaunchAgents/com.duosecurity.ForceLaunchDuoDesktop.plist`
- `/Library/LaunchAgents/com.duosecurity.LaunchDuoDesktop.plist`
- `/Library/Logs/Duo`

**User paths (logged-in user only):**
- `~/Library/Caches/com.duosecurity.duo-device-health`
- `~/Library/Logs/Duo Desktop`
- `~/Library/Preferences/com.duosecurity.devicehealth.localdata.plist`
- `~/Library/Preferences/com.duosecurity.duo-device-health.plist`

**Log files:**
```
~/Library/Logs/ORG/Configure Cisco Duo Desktop <date>.log
~/Library/Logs/ORG/Uninstall Cisco Duo Desktop <date>.log
```

---

## How It Works

### Configure Cisco Duo Desktop.zsh

1. **Create Application Support Directory**
   - Creates the Duo settings folder
   - Creates the `NoAutoLaunchAfterInstall` file

2. **Disable Automatic Updates**
   - Sets `DisabledByAdministrator` and `DisableErrorReporting` to `true` in `Config.plist`

3. **Hide Health Check Rows**
   - Sets `Updates_RowHidden`, `Password_RowHidden`, `Encryption_RowHidden`, and `Firewall_RowHidden` to `true` in `RowDisplayConfiguration.plist`

4. **Set File Permissions**
   - Sets the folder to `root:wheel` with `755`, and both plists to `644`

### Uninstall Cisco Duo Desktop.zsh

1. **Quit Duo Desktop**
   - Quits the app if it's running

2. **Run Duo Uninstaller**
   - Runs Duo's built-in uninstaller
   - Logs a warning and keeps going if it's missing or fails

3. **Remove Services**
   - Unloads and removes the Duo LaunchDaemons and LaunchAgents

4. **Remove Files**
   - Removes the app, logs, user caches and preferences, and forgets the package receipt

5. **Verify Removal**
   - Exits with an error if `Duo Desktop.app` is still there

---

## Usage

**Configure Cisco Duo Desktop.zsh**

Intended to be deployed as a Jamf policy:

- Must be run as root
- Must run before the Duo Desktop install policy
- Mac computers that already have Duo Desktop installed need it uninstalled first, then this script, then the install

**Uninstall Cisco Duo Desktop.zsh**

Intended to be deployed as a Jamf policy:

- Must be run as root
- Runs unattended, with no user prompts

**PPPC - Cisco Duo Desktop.mobileconfig**

Intended to be deployed as a Jamf configuration profile:

- Scope to all Mac computers that have Duo Desktop installed

---

## Notes for Developers

- Duo Desktop 7.x has no configuration profile support for these settings, so the configure script writes them to files instead
- Duo Desktop only reads these settings on a fresh install. Installing over an existing copy doesn't apply them
- `NoAutoLaunchAfterInstall` is left in place, so later installs and upgrades also won't open Duo Desktop automatically
- Automatic updates are off, so new Duo Desktop versions have to be pushed through Jamf
- The uninstall script doesn't remove the Duo settings folder, so a reinstall picks the settings back up
- The "Launch Duo Desktop automatically" switch shows on because the managed login items profile allows Duo's login item
- The PPPC Bluetooth entry uses `Allow`. `AllowStandardUserToSetSystemService` is only valid for Screen Recording and Input Monitoring

[platform-Jamf-shield]: https://img.shields.io/badge/platform-Jamf-blue
[language-zshell-shield]: https://img.shields.io/badge/language-zshell-green