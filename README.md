# DoomBlock

An iOS app that lets you pick any app (or category of apps) on your phone
and block it permanently, using Apple's Screen Time APIs
(`FamilyControls` + `ManagedSettings` + `ManagedSettingsUI`). When a
blocked app is opened, iOS shows a full-screen custom message instead of
launching it — enforced at the OS level, so it works even if DoomBlock
itself isn't running.

## How it works

- **`FamilyControls`** provides `AuthorizationCenter` (permission prompt)
  and `FamilyActivityPicker`, Apple's system app picker. Apple does not
  allow third-party apps to read the raw list of installed apps for
  privacy reasons, so app selection always goes through this picker —
  you get back opaque, non-reversible `ApplicationToken`s, never bundle
  IDs or names.
- **`ManagedSettings`** (`ManagedSettingsStore`) applies a *shield* to the
  selected tokens. Once set, the shield is a system-level restriction
  that persists across app relaunches and device reboots until you
  explicitly clear it — that's what makes the block "permanent" rather
  than a timer-based limit.
- **`ManagedSettingsUI`** (the `DoomBlockShieldConfiguration` extension
  target) supplies the actual blocking screen: title, message, icon, and
  button shown whenever a shielded app is launched. Edit
  `ShieldConfigurationExtension.swift` to change the wording.

## Project layout

```
DoomBlock/
  project.yml                          # XcodeGen project spec
  DoomBlock/                           # main app target
    DoomBlockApp.swift
    ContentView.swift                  # app picker UI + blocked list
    ScreenTimeManager.swift            # authorization + shield logic
    Info.plist
    DoomBlock.entitlements
    Assets.xcassets/
  DoomBlockShieldConfiguration/        # app extension target
    ShieldConfigurationExtension.swift # the blocking message
    Info.plist
    DoomBlockShieldConfiguration.entitlements
```

## Requirements before this will build and run

1. **Apple Developer account** with the **Family Controls** entitlement.
   This is a restricted entitlement — you must request it from Apple at
   https://developer.apple.com/contact/request/family-controls-distribution
   and get approval before you can ship (or in some cases even test
   outside of Xcode-only debugging) an app that uses `FamilyControls`.
2. **A real iOS device running iOS 16+**. Shields do not reliably render
   in the Simulator — test on a physical device.
3. **Xcode 15+** on macOS.
4. Update the bundle identifiers (`com.doomblock.app`,
   `com.doomblock.app.shieldconfiguration`) and the app group
   (`group.com.doomblock.shared`) in `project.yml` and the two
   `.entitlements` files to match your own Apple Developer team/App ID.

## Building the Xcode project

This repo defines the project declaratively with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) instead of a checked-in
`.xcodeproj`, so it stays diff-friendly.

```bash
brew install xcodegen
cd DoomBlock
xcodegen generate
open DoomBlock.xcodeproj
```

In Xcode:
1. Select your Team under **Signing & Capabilities** for both the
   `DoomBlock` and `DoomBlockShieldConfiguration` targets.
2. Confirm both targets show the **Family Controls** and **App Groups**
   capabilities (added automatically from the `.entitlements` files).
3. Build and run on a physical device.

If you'd rather not install XcodeGen, create a new iOS App project in
Xcode manually, add an "App Extension" target of type Shield
Configuration Extension, then drag in the Swift/plist/entitlements files
from this repo into the matching targets.

## Using the app

1. Launch DoomBlock and grant Screen Time permission when prompted.
2. Tap **Select Apps to Block** — this opens Apple's native picker where
   you check off any apps or whole categories (e.g. "Social",
   "Games") you want blocked.
3. As soon as you confirm the picker, the block is applied — no extra
   "save" step, and no time limit. Opening a blocked app now shows the
   DoomBlock message instead of the app.
4. The block stays in effect across app restarts and device reboots.
   Use **Unblock Everything** in DoomBlock to lift it.

## Customizing the blocking message

Edit `blockedConfiguration` in
`DoomBlock/DoomBlockShieldConfiguration/ShieldConfigurationExtension.swift`
— title, subtitle, icon, colors, and button label are all configurable
via `ShieldConfiguration`.

## Known limitations (Apple platform constraints, not bugs)

- You can never get a plain list of "every app on the phone" with names —
  Apple's picker is the only sanctioned selection UI, by design.
- Shields can be lifted by anyone with access to the device unless you
  also set a Screen Time passcode (`AuthorizationCenter` doesn't manage
  this — it's a separate iOS Settings feature you should point users to
  if you want the block to resist tampering).
- The Family Controls entitlement requires Apple approval and is not
  granted instantly.
