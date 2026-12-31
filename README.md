# iOS SwiftUI Components

A dependency-free SwiftUI component library — buttons, cards, charts, forms, navigation, feedback
(toasts, banners, empty/error states), loaders and a theming system — plus a complete example app
built only from the library. Drop components into an iOS app instead of rebuilding the same UI on
every screen.

> **Status — code-complete, not compiled in this environment.** This package was written and
> reviewed as source code on a Linux machine without Xcode or the SwiftUI SDK, so it has **not**
> been compiled or run here. Build it in Xcode (iOS 16+) before relying on it, and please open an
> issue if anything does not compile on your toolchain.

## Problem

Every new iOS project re-creates primary buttons, stat cards, loading skeletons, search bars,
toasts and simple charts. That copy-paste drifts: padding, corner radius, accessibility labels and
error states end up different on each screen.

## Features

- **Theming** — `AppTheme` design tokens (colours, spacing scale, radii, tap target) plus a
  runtime-swappable `Theme` injected via `.appTheme(.teal)` and read with `@Environment(\.appTheme)`;
  presets: standard, teal, violet. Adaptive surface/background colours for dark mode.
- **Buttons** — `PrimaryButton` (loading + disabled), `SecondaryButton`, `DestructiveButton`,
  `IconButton`, `FloatingActionButton`, `LinkButton`
- **Cards** — `InfoCard`, `StatCard`, `ProfileCard`, `ActionCard`, `GradientCard`, `StatGrid`
- **Charts** (shapes only, no dependency) — `BarChartView`, `LineChartView`, `DonutChartView` +
  `ChartLegend`, `SparklineView`, `HorizontalBarChart`, `ProgressBarRow`
- **Forms** — `LabeledTextField` (inline error), `LabeledSecureField` (show/hide), `SearchBar`
  (clear button), `ToggleRow`, `OTPField` (paste/SMS-autofill friendly), `AmountField` (₹ prefix +
  balance validation), `PickerRow`, `CheckboxRow`, `QuantityStepper` (VoiceOver adjustable)
- **Navigation & lists** — `AvatarView` (deterministic colour), `ListRow` (icon/subtitle/badge/
  chevron), `ChipSelector`, `SegmentedSelector`, `StepIndicator`, `RatingView`
- **Feedback** — `BannerView` (info/success/warning/error, dismissible), `EmptyStateView`,
  `ErrorStateView` (retry), toast via `.toast($item)` with auto-dismiss, `BadgeView`, `ProgressRing`
- **Loaders** — `ShimmerView`, `SkeletonCard`, `LoadingOverlay`
- **Models & validation** — `StatItem`, `ListRowItem`, `ChipItem`, `ToastItem`; pure, unit-tested
  `Validators` (email, Indian mobile, password issues, amount vs balance)
- **Helpers** — `.cardStyle()`, keyboard-dismiss, `Double.asINR` Indian-format currency
- Accessibility labels/traits on interactive elements; Dynamic Type friendly fonts; 44pt tap targets

## Screenshots

No screenshots are bundled — the package has not been run in Xcode in this environment, and staged
images would be misleading. Add `Examples/` to a sample app target (below) to see every component
live: Dashboard, Charts, Forms and Settings tabs. Real screenshots can be captured from that app
into `docs/screenshots/` after the first Xcode build.

## Quickstart

### Swift Package Manager (Xcode)

1. In Xcode: **File → Add Package Dependencies…**
2. Enter the repository URL: `https://github.com/arun23133/ios-swiftui-components`
3. Add the `SwiftUIComponents` library to your app target.

Or reference it from your `Package.swift`:

```swift
dependencies: [
    // Until the first version tag is published, track the branch:
    .package(url: "https://github.com/arun23133/ios-swiftui-components", branch: "main")
]
```

### Example app

Create a sample iOS app target, add the files in `Examples/` (`ExampleApp.swift` is the `@main`
entry with Dashboard/Charts/Forms/Settings tabs; `ShowcaseView.swift` is a single-screen gallery),
link the `SwiftUIComponents` library, and run. If the target already has an `@main` entry point,
remove it (or drop `ExampleApp.swift` and show `ShowcaseView` from your own entry) — two `@main`
types will not compile.

## Usage

```swift
import SwiftUI
import SwiftUIComponents

struct HomeView: View {
    @State private var email = ""
    @State private var toast: ToastItem?
    @State private var filter: String? = "all"

    var body: some View {
        VStack(spacing: 16) {
            GradientCard(title: "Main Wallet balance", value: 24500.75.asINR)
            ChipSelector(items: [.init(id: "all", title: "All"),
                                 .init(id: "income", title: "Income")],
                         selectedID: $filter)
            BarChartView(points: [.init(label: "Mon", value: 40),
                                  .init(label: "Tue", value: 65),
                                  .init(label: "Wed", value: 30)])
            LabeledTextField(label: "Email", placeholder: "you@example.com", text: $email,
                             error: email.isEmpty || Validators.isValidEmail(email)
                                 ? nil : "Enter a valid email",
                             keyboardType: .emailAddress)
            PrimaryButton(title: "Continue", systemImage: "arrow.right") {
                toast = ToastItem(message: "Saved")
            }
        }
        .padding()
        .toast($toast)
        .appTheme(.standard) // or .teal / .violet / your own Theme
    }
}
```

More snippets:

```swift
// Empty and error states
EmptyStateView(title: "No transactions", message: "Your activity will appear here.",
               systemImage: "tray", actionTitle: "Send money") { /* navigate */ }
ErrorStateView(message: "Could not load. Check your connection.") { /* retry */ }

// Banner + progress
BannerView(message: "You are offline. Changes will sync later.", style: .warning) { /* dismiss */ }
ProgressRing(progress: 0.72)
ProgressBarRow(label: "Food", valueText: 4215.asINR, fraction: 0.42)

// Forms
OTPField(code: $code)                                   // 6 boxes, SMS autofill
AmountField(label: "Amount", text: $amount, maximum: 24500.75)
PickerRow(label: "City", options: ["Belagavi", "Mumbai"], selection: $city)
CheckboxRow(title: "I agree to the terms", isChecked: $agreed)
QuantityStepper(value: $guests, range: 1...8, label: "Guests")

// Navigation pieces
StepIndicator(steps: ["Details", "Verify", "Done"], currentIndex: 1)
ListRow(item: .init(title: "Notifications", systemImage: "bell", badgeCount: 3)) { /* open */ }
RatingView(rating: $rating)
```

## Architecture

```
Package.swift                  SPM manifest (iOS 16+, library + test target)
Sources/SwiftUIComponents/
  Theme/       AppTheme tokens + Theme value type + environment injection
  Models/      StatItem, ListRowItem, ChipItem, ToastItem, Validators
  Buttons/     Primary / Secondary / Destructive / Icon / FAB / Link
  Cards/       Info / Stat / Profile / Action / Gradient / StatGrid
  Charts/      Bar, line, donut + legend, sparkline, horizontal bars, progress row
  Forms/       Text/secure/search/toggle, OTP, amount, picker, checkbox, stepper
  Navigation/  Avatar, list row, chips, segmented, step indicator, rating
  Feedback/    Banner, empty/error states, toast, badge, progress ring
  Loaders/     Shimmer, skeleton card, loading overlay
  Extensions/  View helpers and INR formatting
Examples/      ExampleApp (4 tabs) + ShowcaseView gallery — not part of the library product
Tests/         XCTest: formatting, validators, theme, toast identity, sparkline maths
```

Each component is a plain SwiftUI `View` struct with a public initializer and no global state, so
you can use one component without adopting the whole theme.

## Limitations (honest)

- **Not compiled in this environment** (Linux, no Xcode/SwiftUI SDK) —
  written and reviewed as source; build in Xcode (iOS 16+) before relying
  on it and open an issue if anything does not compile on your toolchain.
  No screenshots are bundled rather than staging fake ones.
- iOS 16+ only; no macOS/watchOS availability pass yet, and no snapshot
  tests or DocC documentation yet (see Roadmap).
- Components are UI only — no networking, persistence or business logic;
  example data in `Examples/` is illustrative.

## Roadmap

- [ ] Verify build on Xcode (macOS CI workflow included), then tag and publish 0.2.0
- [ ] Dark-mode audit with real screenshots and snapshot tests
- [ ] DocC documentation and a component gallery app target in the package
- [ ] Date/time picker rows, bottom-sheet and alert helpers
- [ ] macOS / watchOS availability pass

## Contributing

Issues and pull requests are welcome. Please keep components dependency-free, include a `#Preview`
or example usage, add accessibility labels, and note the iOS/Xcode version you tested on.

## License

MIT — see [LICENSE](LICENSE).
