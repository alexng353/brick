# Brick - Developer Documentation

Technical documentation for building and contributing to Brick.

---

## Quick Start

```bash
# Clone the repo
git clone <repo-url>
cd brick

# Generate Xcode project (required - .xcodeproj is not in git)
just generate   # or: xcodegen generate

# Open in Xcode
just open       # or: open Brick.xcodeproj

# Build and run on device
just run        # or press ⌘R in Xcode
```

> **Note:** We use [xcodegen](https://github.com/yonaskolb/xcodegen) to generate the Xcode project from `project.yml`. This avoids merge conflicts in `.xcodeproj` files.

---

## Tech Stack

- **Language**: Swift 5.9+
- **UI**: SwiftUI
- **Minimum iOS**: 16.0
- **Architecture**: MVVM + Services

---

## Requirements

- Xcode 15.0+
- Physical iOS device (Screen Time APIs don't work in simulator)
- Apple Developer Account with Family Controls capability

---

## Project Setup

### 1. Install Dependencies

```bash
# Install xcodegen (generates Xcode project from project.yml)
brew install xcodegen

# Install just (command runner - optional but recommended)
brew install just
```

### 2. Generate Xcode Project

```bash
cd /path/to/brick
just generate   # or: xcodegen generate
```

This creates `Brick.xcodeproj` from `project.yml`. You'll need to regenerate after:
- Pulling changes that modify `project.yml`
- Adding/removing source files

### 3. Configure Signing

1. Select the `Brick` target → Signing & Capabilities
2. Set your Development Team
3. Repeat for `BrickMonitor` target

### 3. Family Controls Entitlement

The app requires Apple's "Family Controls" capability:
1. Go to [Apple Developer Portal](https://developer.apple.com/account/resources/identifiers/list)
2. Select your App ID
3. Enable "Family Controls" capability
4. Apple typically approves within a few days

### 4. Build & Run

Press `⌘R` with your iPhone connected.

---

## Project Structure

```
Brick/
├── BrickApp.swift                 # App entry point and routing
├── Models/
│   ├── BrickSession.swift         # Active lock session
│   ├── BlockingProfile.swift      # Saved app groups
│   ├── EmergencyExitState.swift   # Exit counter
│   ├── QRSecret.swift             # QR code secret
│   └── AppState.swift             # Central state manager
├── Services/
│   ├── KeychainService.swift      # Secure storage
│   ├── ScreenTimeService.swift    # Screen Time API wrapper
│   └── QRCodeService.swift        # QR generation & scanning
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── LockScreenViewModel.swift
│   └── QRSetupViewModel.swift
├── Views/
│   ├── Home/HomeView.swift
│   ├── Profiles/
│   │   ├── ProfilesView.swift
│   │   └── ProfileEditorView.swift
│   ├── Setup/
│   │   ├── DurationPickerView.swift
│   │   └── QRSetupView.swift
│   ├── Brick/
│   │   ├── LockScreenView.swift
│   │   └── QRScannerView.swift
│   ├── Onboarding/OnboardingView.swift
│   └── Components/
│       ├── TimerDisplayView.swift
│       └── EmergencyExitButton.swift
└── Extensions/
    └── Date+Extensions.swift

BrickMonitor/
├── BrickMonitorExtension.swift    # Auto-unbrick extension
├── Info.plist
└── BrickMonitor.entitlements
```

---

## Key Frameworks

| Framework | Purpose |
|-----------|---------|
| `FamilyControls` | Authorization & app picker |
| `ManagedSettings` | Apply/remove app shields |
| `DeviceActivity` | Schedule auto-unbrick |
| `AVFoundation` | QR code scanning |
| `CoreImage` | QR code generation |
| `Security` | Keychain storage |

---

## Architecture

### Screen Time Flow

```
User grants permission
        ↓
FamilyActivityPicker → Select apps
        ↓
ManagedSettingsStore.shield.applications = tokens
        ↓
Apps are blocked system-wide
        ↓
QR scan / Emergency / Timer expires
        ↓
ManagedSettingsStore.shield.applications = nil
```

### Data Persistence

| Data | Storage | Reason |
|------|---------|--------|
| QR Secret | Keychain | Security |
| Emergency Exits | Keychain | Tamper resistance |
| Brick Session | Keychain | Persistence |
| Profiles | Keychain | Persistence |

---

## Building from Terminal

```bash
# Generate Xcode project (if using xcodegen)
cd /Users/alex/brick
xcodegen generate

# Build for device
xcodebuild -project Brick.xcodeproj \
  -scheme Brick \
  -destination 'id=DEVICE_ID' \
  -allowProvisioningUpdates \
  build

# Install
xcrun devicectl device install app \
  --device DEVICE_ID \
  path/to/Brick.app

# Launch
xcrun devicectl device process launch \
  --device DEVICE_ID \
  dev.alexng.brick
```

---

## Security Considerations

| Concern | Mitigation |
|---------|------------|
| App deletion bypass | ManagedSettings shields persist after deletion |
| Keychain tampering | iOS hardware-backed security |
| QR code guessing | 32-char cryptographic random secret |
| Infinite bricking | 24-hour maximum enforced |

---

## Known Limitations

1. **Simulator**: Screen Time APIs require physical device
2. **System apps**: Phone, Messages, Settings cannot be blocked
3. **Entitlement**: Requires Apple approval for Family Controls
4. **Tokens**: FamilyActivitySelection tokens can't be directly serialized (we store the encoded data)

---

## Contributing

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

---

## License

MIT License

