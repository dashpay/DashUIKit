# Feedback

Status, progress, and notification visuals.

---

## Toast

File `Components/Toast.swift` · **UIKit only**
(`#if canImport(UIKit)`)

A blurred, rounded toast: leading status icon, message, and an optional dismiss (✕)
button. Background is a `systemUltraThinMaterialDark` blur under `Color.dash.toastBackground`.

```swift
Toast(
    style: .success,
    message: "Done",
    onDismiss: { /* hide */ }   // nil → no dismiss button
)
```

**`ToastStyle`** — `.warning` · `.info` · `.error` · `.success` · `.copied` · `.loading`
· `.noInternet`. Each draws a `DashIcon.Toast` case (`.warning`, `.info`, …, `.noWifi`
for `.noInternet`). `.loading` instead renders the DS `LoadingSpinner`.

VoiceOver reads only the message; the icon is hidden from it. When the style matters to a
listener and the message does not say it, pass an `accessibilityLabel:` to read instead of
the message. It is a `Text`: a literal `Text("…")` is looked up in the app's main bundle,
`Text("…", bundle: .module)` in a package's, and a `String` variable is read as is. VoiceOver
reads it when focus lands on the message (the dismiss button is a separate stop); announcing
the toast as it appears is the host's job, like its presentation. The label replaces the
message's, for UI tests too, so build it from the same localized message, and add the new
key to the host's strings like any other:

```swift
Toast(style: .error, message: paymentFailed,
      accessibilityLabel: Text("Error, \(paymentFailed)")) // key "Error, %@"
```

The dismiss button reads "Close", in English whatever the language: DashUIKit ships no
translations. Pass a `dismissAccessibilityLabel:` (a `Text`, localized by the host in the same
way) when the host is localized, or when another control on screen reads "Close" too, such as
the header button of a `BottomSheet` under the toast; `nil` keeps the default. Without
`onDismiss` there is no button, and the label is not used. UI tests find the button by its
accessibility identifier, `toast-close`, which does not change with the language; Voice Control
finds it by its label:

```swift
Toast(style: .info, message: anotherRequestArrived,
      dismissAccessibilityLabel: Text("Dismiss request notice"),
      onDismiss: { /* hide */ })
```

This is just the toast *view* — presentation/animation/auto-dismiss timing is the host's
responsibility (e.g. overlay it and drive visibility yourself).

---

## SystemMessageView

File `Components/SystemMessageView.swift`

An icon-led system banner with optional subtitle, up to two action buttons, and an
optional close button. The default icon is the bundled `warning_triangle` asset, and the
default background is a lightly tinted DS gray.

```swift
SystemMessageView(
    title: "Address expired",
    subtitle: "Generate a new receiving address.",
    buttonName: "Renew",
    onAction: { /* handle action */ },
    onClose: { /* dismiss */ }
)
```

The action buttons are regular `DashButton`s, so use the host to decide whether to show
one or two of them.

The close button reads "Close". Pass a `closeAccessibilityLabel:` when another control on
screen reads "Close" too, such as the header button of a `BottomSheet` around the message;
`nil` keeps the default, and without an `onClose` the label has no effect. It is a `Text`: a
literal `Text("…")` is looked up in the app's main bundle, `Text("…", bundle: .module)` in a
package's, and a `String` variable is read as is. UI tests find the button by its
accessibility identifier, `systemmessage-close`, which does not change with the language; Voice
Control finds it by its label:

```swift
SystemMessageView(title: addressExpired,
                  closeAccessibilityLabel: Text("Dismiss address notice"),
                  onClose: { /* dismiss */ })
```

---

## ModalDialog

File `Components/ModalDialog.swift`

A dialog card: an optional icon (`.warning`, the yellow tile), a heading, any number of
paragraphs drawn as one text with a blank line between them, and one or two full-width
buttons. The secondary action sits above the primary one; a `.destructive` action is drawn
`tintedRed` whichever button it is, every other one `tintedGray`. The card is at most 330 pt wide and only
lays itself out: the host presents it, over a dim, centred. Text taller than the space
the host gives scrolls inside the card, and the buttons stay visible.

```swift
ModalDialog(
    icon: .warning,
    heading: "Keys left on your identity",
    paragraphs: [question, warning],
    primaryAction: .init(title: "Turn them off", role: .destructive) { /* … */ },
    secondaryAction: .init(title: "Leave them") { /* … */ }
)
```

VoiceOver reads the heading as a header, then the paragraphs in order; the icon is
hidden. The card carries the `isModal` trait, so VoiceOver does not reach the screen
behind it while it is shown, even in a host's `ZStack`. The heading uses the `headline` token, which is bold where the Figma `Dialogue`
component draws it semibold.

---

## LoadingIllustration / LoadingSpinner

File `Components/Illustrations/LoadingIllustration.swift`

`LoadingSpinner` is an iOS-style activity indicator built from `spokeCount` capsules in a
ring. The spokes are static; a bright "head" steps clockwise while the others fade
(comet-tail opacity), crossfading between steps — mirroring `UIActivityIndicatorView`.
It steps clockwise in right-to-left layouts too.

```swift
LoadingSpinner(size: 24, color: .gray, spokeCount: 12, duration: 1)
```

`LoadingIllustration` wraps the spinner centered in a fixed square frame (defaults match
the Maya design: a 61.73 spinner in a 90×90 frame).

```swift
LoadingIllustration()                                   // 61.73 spinner, DS blue, 90×90
LoadingIllustration(size: 32, color: .red, containerSize: 64)
```

Defaults: `size: 61.73`, `color: LoadingSpinner.defaultColor` (DS blue), `containerSize: 90`.

---

## SuccessIllustration / ErrorIllustration

Files `Components/Illustrations/SuccessIllustration.swift`,
`Components/Illustrations/ErrorIllustration.swift`

90×90 circular status badges — a green circle with a checkmark, and a red circle with an
✕ (both from bundled assets). No parameters.

```swift
SuccessIllustration()
ErrorIllustration()
```

---

## InfoRoundIcon

File `Components/Icons/InfoRoundIcon.swift` · public

A code-drawn round "i" — a filled disc with a white glyph — for the "there is more to say
about this" affordance. Geometry is normalized from a 19×19 SVG, so stem and dot keep
their weight and position at any `size`.

```swift
InfoRoundIcon()                                             // 19pt, Blue disc
InfoRoundIcon(size: 20, color: Color.dash.gray300Alpha70)   // muted, beside a menu title
```

The disc reads `Color.dash.blue` by default and the glyph `Color.dash.white`, so both
follow the palette instead of a baked-in hex. `MenuItem` renders it for
`MenuItemInfo.round`. The glyph is the same in right-to-left layouts.

---

## XmarkIcon

File `Components/Icons/XmarkIcon.swift` · public

A code-drawn "✕" close icon (a `Shape` with two round-capped diagonals, mirroring a 9×9
SVG), so it scales cleanly to any size without an asset. Used by `Toast`'s dismiss button.
The cross is the same in right-to-left layouts.

```swift
XmarkIcon(size: 24, color: .white, lineWidth: 2)
```

> Prefer this over the bundled `navigationbar-close` asset when the close control
> is drawn at a non-standard size or needs to take the surrounding tint: being a
> `Shape`, it stays crisp at any `size` and honours `color` / `lineWidth`. The
> asset remains the right choice where the navigation bar's exact artwork is
> wanted.

---

## CheckmarkIcon

File `Components/Icons/CheckmarkIcon.swift` · public

A code-drawn "✓" selection mark (a `Shape` stroking the polyline of a 15×12 SVG, round
caps and joins). Backs `MenuItemAccessory.selection`. The tick is the
same in right-to-left layouts.

```swift
CheckmarkIcon(size: 24, color: .white, lineWidth: 3)
```

> `size` sets the **width**; the height follows the source aspect ratio (12/15), unlike
> `XmarkIcon`, whose artwork is square. The default colour is `Color.dash.blue` — the
> token the source SVG's `#008DE4` corresponds to — so the mark follows the palette
> rather than a frozen hex.

---

## ChevronIcon

File `Components/Icons/ChevronIcon.swift` · public

A code-drawn chevron, in any of the four directions (a `Shape` stroking the polyline of a
7×12 SVG, round caps and joins). `ConverterCard` puts one on every row that carries an
`onTap`, so a row that opens a picker reads as one at rest.

```swift
ChevronIcon()                                    // points right, 12pt tall
ChevronIcon(direction: .down, size: 16)
ChevronIcon(direction: .left, color: Color.dash.blue, lineWidth: 2)
```

| Property | Default | Notes |
| --- | --- | --- |
| `direction` | `.right` | `.right` / `.left` / `.up` / `.down` |
| `size` | `12` | The **long** side — height for left/right, width for up/down |
| `color` | `Color.dash.gray300Alpha90` | The palette entry for the source SVG's `#B0B6BC` at 90% |
| `lineWidth` | `1.6` | Source stroke width |

> Only the `.right` chevron is drawn; the rest are that glyph rotated, so all four share one
> geometry and one line weight. The frame swaps axes with the rotation, so a `.up` / `.down`
> chevron measures wider than tall and lays out without a gap beside it.
>
> `.left` and `.right` are named for a left-to-right layout and swap in a right-to-left one, so
> a disclosure chevron needs no direction of its own; `.up` and `.down` keep
> pointing the same way.

