# GeoZ iOS

Native iPhone app for GeoZ's geo-economic supply chain intelligence platform.

This repository contains the standalone iOS client only. It is intentionally separated from the GeoZ web repository so mobile app work, release history, and iOS-specific architecture do not get mixed with the web frontend.

## Product Scope

GeoZ iOS brings the core GeoZ workflows to iPhone:

- `Build`: search a company, commodity, or ticker and construct a live workspace
- `Globe`: explore the 3D globe and geo-linked supply chain context
- `Live`: review live pulse, news, OSINT, and Telegram-linked intelligence
- `Chain`: inspect supply chain structure and trace relationships
- `My Account`: manage account state, theme, and product guidance

The app preserves GeoZ's dark visual identity, blue accent behavior, and tier/status color semantics from the web product while adapting the experience to native SwiftUI patterns.

## Tech Stack

- SwiftUI
- SceneKit for the interactive globe
- Native iOS navigation, sheets, lists, search, and refresh patterns
- iOS 18+ deployment target

## Repository Structure

```text
GeoZ-iOS/
├── GeoZ/                # App source
├── GeoZ.xcodeproj/      # Xcode project
└── project.yml          # XcodeGen project definition
```

Key source areas:

- `GeoZ/Views`: screen and component implementations
- `GeoZ/ViewModels`: state and interaction logic
- `GeoZ/Services`: API clients and backend integration
- `GeoZ/Models`: app data models
- `GeoZ/Styles`: theme, colors, and visual tokens

## Local Development

### Requirements

- Xcode with an iOS Simulator runtime installed
- iOS 18+ SDK support

### Open in Xcode

Open:

- `GeoZ.xcodeproj`

### Build from Terminal

```bash
xcodebuild \
  -project GeoZ.xcodeproj \
  -target GeoZ \
  -configuration Debug \
  -sdk iphonesimulator \
  CODE_SIGNING_ALLOWED=NO \
  build
```

### Run on a Booted Simulator

```bash
xcrun simctl install booted build/Debug-iphonesimulator/GeoZ.app
xcrun simctl launch booted com.randomz.GeoZ
```

## Current Design Direction

The current iOS pass is focused on:

- reducing web-dashboard density on small screens
- making navigation more native to iPhone
- keeping the globe as the hero surface
- replacing custom mobile UI patterns with SwiftUI-native ones where appropriate
- preserving GeoZ brand color behavior instead of introducing a new palette

## Notes

- This repo is the iOS app only.
- The GeoZ web app lives in a separate repository/codebase.
- Build artifacts are intentionally excluded from version control.
