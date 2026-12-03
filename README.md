# DashUIKit

A SwiftUI design-system library for Dash Core Group apps. It ships reusable UI
components, design tokens (colors and typography), illustrations, and a handful of
layout utilities — everything needed to assemble Dash product screens with a
consistent look.

Every component is **presentational and value-driven**: it owns no business logic,
networking, or persistence. You pass in formatted strings, flags, bindings, and
callbacks; the component renders and reports user intent back to you.

- **Platforms:** iOS 18+ / macOS 15+
- **Swift tools:** 6.3
- **Module:** `import DashUIKit`

## Installation

Swift Package Manager. Add the dependency to your `Package.swift`:

```swift
.package(url: "https://github.com/dashpay/DashUIKit.git", exact: "X.Y.Z") // the latest tag under Releases
```

…or in Xcode: **File ▸ Add Package Dependencies…** and paste the repo URL.

Releases are tagged every Friday from `master` (`.github/workflows/release.yml`). The
library stays on 1.x.y: a minor release can carry a breaking change (a PR titled with
`!`), so pin an exact version, or track `master`, rather than `from:` /
`upToNextMajor`.

Then `import DashUIKit` wherever you build views.

## Quick start

```swift
import SwiftUI
import DashUIKit

struct Example: View {
    @State private var amount = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Send")
                .dashFont(.title2)                       // DS typography + line height
                .foregroundStyle(Color.dash.primaryText) // DS color token

            DashButton(
                text: "Continue",
                fillsWidth: true,
                size: .large,
                style: .filledBlue
            ) {
                // handle tap
            }
        }
        .padding()
        .background(Color.dash.primaryBackground)
    }
}
```

## Documentation

Per-component reference lives in [`docs/`](docs/README.md) — open the index to see
the full catalog (API, props, behavior, and usage snippets). Use it to check whether
a component already exists before building your own.

## Component catalog

| Component | What it is | Doc |
|---|---|---|
| `DashButton` | Themed button — 4 sizes × 12 styles, icons, loading, full-width | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `DashSwitch` | DS-tinted toggle | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `SwitchView` | DS-drawn switch; a native `Toggle` to VoiceOver | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `SearchBar` | Search field with an animated cancel button | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `AddressFieldView` | Labeled text field (label / field / help text) with optional QR, clear and error state | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `Criteria` | Requirement check-list — `Criterion` rows in six states | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `SegmentedControl` | Sliding-pill segmented control, text-only or with icons | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `NumericKeyboardView` | Locale-aware on-screen number pad with action button | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `VotePill` | Vote count + thumb (block / approve) or expand chevron; idle, selected, busy, disabled | [Buttons & inputs](docs/buttons-and-inputs.md) |
| `EnterAmountView` | Amount-entry screen control — single & dual-swap modes | [Amount & currency](docs/amount-and-currency.md) |
| `SwapAmountView` | Animated primary/secondary amount display | [Amount & currency](docs/amount-and-currency.md) |
| `DashAmount` | Renders a duffs `Int64` as a formatted Dash amount + symbol | [Amount & currency](docs/amount-and-currency.md) |
| `DashBalanceView` | Trailing balance (Dash amount + fiat sub-line) | [Amount & currency](docs/amount-and-currency.md) |
| `DashPickerView` | Compact inline segmented option picker | [Amount & currency](docs/amount-and-currency.md) |
| `CurrencyOption` | Fiat / Dash / coin enum driving symbols & display names | [Amount & currency](docs/amount-and-currency.md) |
| `CoinSelector` | Coin row — icon, name/code, price or "halted" badge | [Lists & rows](docs/lists-and-rows.md) |
| `MenuItem` | Settings/menu row with flexible trailing accessory | [Lists & rows](docs/lists-and-rows.md) |
| `RadioButtonRow` | Selectable row — radio or checkbox style | [Lists & rows](docs/lists-and-rows.md) |
| `List1View` | Simple label ↔ value row | [Lists & rows](docs/lists-and-rows.md) |
| `List8View` | Label ↔ value row with an optional avatar | [Lists & rows](docs/lists-and-rows.md) |
| `NavigationBar` | Custom three-slot nav bar + `NavigationBarElement` buttons | [Navigation & containers](docs/navigation-and-containers.md) |
| `NavigationBarCircleButton` / `NavigationBarCircleMenu` | Bar button / menu in the nav circle, for actions with no bundled element | [Navigation & containers](docs/navigation-and-containers.md) |
| `NavigationBarCircleIcon` | The nav bar's 34pt token circle around any icon | [Navigation & containers](docs/navigation-and-containers.md) |
| `BottomSheet` | Sheet chrome (grabber + nav bar) with self-sizing support | [Navigation & containers](docs/navigation-and-containers.md) |
| `FilterBar` | Bottom "Filtered by" bar with a round filter button; a toast can take the caption's place | [Navigation & containers](docs/navigation-and-containers.md) |
| `MenuViewModifier` | Card chrome — rounded background + shadow | [Navigation & containers](docs/navigation-and-containers.md) |
| `Toast` | Blurred toast — warning/info/error/success/copied/loading/noInternet; optional VoiceOver labels for the message and the dismiss button | [Feedback](docs/feedback.md) |
| `SystemMessageView` | Icon-led banner — subtitle, up to two buttons, optional close button with its own VoiceOver label | [Feedback](docs/feedback.md) |
| `ModalDialog` | Dialog card — warning icon, heading, paragraphs, one or two stacked buttons (one destructive) | [Feedback](docs/feedback.md) |
| `LoadingIllustration` / `LoadingSpinner` | iOS-style activity spinner | [Feedback](docs/feedback.md) |
| `SuccessIllustration` / `ErrorIllustration` | 90×90 status badges | [Feedback](docs/feedback.md) |
| `XmarkIcon` | Code-drawn close (✕) icon | [Feedback](docs/feedback.md) |
| `CheckmarkIcon` | Code-drawn selection (✓) mark | [Feedback](docs/feedback.md) |
| `ChevronIcon` | Code-drawn chevron, in any of the four directions | [Feedback](docs/feedback.md) |
| Geometry helpers | `readingFrame`, `ScrollViewWithOnScrollChanged`, `scaleToFitWidth` | [Utilities](docs/utilities.md) |
| Foundation | `Color.dash.*`, `Font.dash.*`, `.dashFont`, `DashIconSource` | [Foundation](docs/foundation.md) |

## Project layout

```
Sources/DashUIKit/
  Button/            DashButton
  Components/        Components (EnterAmount/, Geometry/, Icons/, Illustrations/)
  Table List/        List1View, List8View
  ViewModifiers/     MenuViewModifier
  Foundation/        Color / Font / typography / Image / Bundle helpers
  Resources/         Media.xcassets (colors, icons, illustrations)
```

## License

MIT — see the per-file headers.
