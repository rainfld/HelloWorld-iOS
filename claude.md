# HelloWorld-iOS Project Context
iOS 26 SwiftUI app targeting iPhone.

## Tech Stack
- **Language:** Swift 6 (Strict Concurrency)
- **Framework:** SwiftUI
- **Minimum iOS:** 17.0
- **Architecture:** MVVM

## Build & Test Commands
- **Build (Simulator):** `xcodebuild -scheme HelloWorld -destination 'platform=iOS Simulator,name=iPhone 15' build`
- **Run (Simulator):** `xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/HelloWorld.app && xcrun simctl launch booted com.example.helloworld`
- **Lint:** `swiftlint`

## Development Rules
- Use `@Observable` for ViewModels.
- Always include a `#Preview` block in SwiftUI views.
- No UIKit unless explicitly requested.
- Use SF Symbols for all icons.