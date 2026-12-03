# Lists & rows

Row components for building lists, menus, and selection screens. None of them draw their
own dividers or backgrounds — compose them in your own `VStack`/`List` and add separators
as needed.

---

## CoinSelector

File `Components/CoinSelector.swift`

A coin/asset row: leading icon (your view), name + code stacked, and a flexible trailing
slot — a price/network readout or a "halted" badge. Generic over the icon view.

```swift
CoinSelector(
    name: "Rune",
    code: "RUNE",
    network: "Maya",                 // optional second trailing line
    trailing: .price("$0.40")        // CoinSelectorTrailing?
) {
    Image("rune-icon").resizable().frame(width: 30, height: 30)   // @ViewBuilder icon
}
```

**`CoinSelectorTrailing`**:

- `.price(String)` — price line; if `network` is set it appears beneath it.
- `.halted` — renders a localized **"halted"** badge and dims the whole row to 50% opacity.

Name truncates with `…` on overflow. The row sets `contentShape(.rect)` so the whole area
is tappable when you wrap it in a `Button`.

---

## MenuItem

File `Components/MenuItem.swift`

A settings/menu row: optional leading icon, title with optional inline info glyph, optional
help text, and a flexible trailing **accessory**.

```swift
MenuItem(
    leadingIcon: DashIcon.Menu.send.source,  // DashIconSource?
    title: "Network fee",
    helpText: "Estimated cost for this transaction",
    info: .round(color: Color.dash.gray300Alpha70),
    accessory: .text("0.0001 DASH")
)
```

**`MenuItemInfo`** — the glyph beside the title, when the row has something to explain:

- `.round(color: Color)` — the design system's `InfoRoundIcon`, recoloured to suit the row
- `.icon(DashIconSource)` — any other glyph

**`MenuItemAccessory`** — the trailing look (extend this enum rather than overriding
per-call fonts/colors, to keep rows consistent):

- `.none`
- `.toggle(isOn: Binding<Bool>)` — a `SwitchView` (the design system's switch, not the
  system green `Toggle`); it takes the row's enabled state from the environment, and
  assistive technologies read it under the row's title
- `.text(String)`
- `.button(DashButton)` — embed a `DashButton`
- `.balance(dash: Int64, sign: DashAmountSign = .negativeOnly, fiat: String? = nil)` —
  a `DashAmount` (duffs) with an optional pre-formatted fiat sub-line. The fiat line is
  hidden for zero / `.max` / `.min` amounts. The library only renders the fiat string you
  pass — it does no conversion.
- `.selection(isSelected: Bool)` — a `CheckmarkIcon` on the chosen row of a picker list.
  Unselected rows keep the mark's slot (drawn at zero opacity), so nothing shifts
  horizontally as the selection moves.

**`action`** — optional, set through `MenuItem(…, action:)`. The icon and text become one
button that runs it, and the accessory stays a separate element, so a row that opens an
explainer and carries a switch exposes both: the explainer under the title, the switch
under the title too, as a switch. Without `action` the row has no tap behaviour of its own.

```swift
MenuItem(
    title: "Advanced mode",
    info: .round(color: Color.dash.gray300Alpha70),
    accessory: .toggle(isOn: $isAdvanced),
    action: { showExplainer = true }
)
```

---

## ConverterCard

File `Components/ConverterCard/ConverterCard.swift`

A two-row source/destination card with a seam-centered arrow badge. Each row is wrapped
in shared card chrome; passing `onSwap` makes the badge tappable and rotates the arrow,
omitting it leaves a static down arrow. UI tests find the tappable badge by its accessibility
identifier, `convertercard-swap`.

```swift
ConverterCard(
    fromItem: ConverterCardItem(
        icon: .system("bitcoinsign.circle.fill"),
        title: "Coinbase",
        subtitle: "Dash Wallet",
        dashBalance: 420_000_000,
        fiat: "$410.00"
    ),
    toItem: ConverterCardItem(
        icon: .system("d.circle.fill"),
        title: "Dash",
        dashBalance: 123_456_789,
        fiat: "$120.00",
        showsBalance: false
    ),
    onSwap: { /* swap rows */ }
)
```

### ConverterCardItem

Display data for one row in `ConverterCard`. Use the plain fields for icon/title/subtitle/
balance/fiat, or override the leading/trailing content with `iconView` / `trailingView`.
`subtitleLineLimit` controls wrapping; `showsBalance` hides the trailing amount when
`false`.

### ConverterCardRow

Internal helper that applies the shared rounded card chrome and reports its height. It is
not intended for direct use.

### ConverterArrowBadge

Internal seam badge: static `arrow-down` without swapping, or tappable
`diagonal-up-down` when `onSwap` is supplied. It is also an internal helper.

---

## TransactionView

File `Components/Transaction/TransactionView.swift`

A transaction row with a leading icon, optional status badge, title/time/detail text, and
a trailing Dash amount plus optional fiat line. Pass `action` to make the whole row
tappable; omit it for a static row.

```swift
TransactionView(
    icon: .system("arrow.down.circle.fill"),
    title: "Received",
    subtitle: "8:34 AM",
    details: "Processing",
    dashAmount: 6_791_000,
    amountSign: .always,
    fiat: "$ 1.87",
    action: { /* open details */ }
)
```

The amount is a raw duff value (`Int64`, 10⁸ per Dash) rendered via `DashAmount`.

---

## RadioButtonRow

File `Components/RadioButtonRow.swift`

A tappable selectable row with title, optional subtitle, optional trailing text, optional
leading icon, and a selection indicator in one of two styles.

```swift
RadioButtonRow(
    title: "Standard fee",
    subtitle: "Secondary text",      // optional
    trailingText: "-10%",            // optional
    icon: .system("star.fill"),      // optional DashIconSource
    isSelected: true,
    style: .radio,                   // .radio (default) or .checkbox
    action: { /* select */ }
)

// A list of options where the chosen one's title turns blue:
RadioButtonRow(title: "Date: Old to new", isSelected: true, highlightsSelectedTitle: true) { }
```

**`Style`** — `.radio` (a ring that thickens/fills blue when selected) or `.checkbox`
(draws `DashIcon.Checkbox.checkmarkChecked` / `.checkmarkUnchecked`). Row min-height is
60 with a subtitle, otherwise 54; the whole row is the tap target.

**`highlightsSelectedTitle`** (second initializer) — a selected `.radio` row draws its title in
`Color.dash.blueText`. A checkbox title keeps its colour. The first initializer passes `false`.

**Disabled** — inside `.disabled(true)` (the row's own or an ancestor's) the row takes the system's
disabled look and ignores taps: an option the host shows but cannot
offer yet. The indicator still follows `isSelected`, so pass `false` for such an option.

**Accessibility** — the row is one button, and the indicator image is not read. A radio row has
the `isSelected` trait when selected. A checkbox row has `isToggle`, so it is on or off to
VoiceOver, as a system `Toggle` is. The leading `icon` is hidden.

---

## List1View

File `Table List/List1View.swift`

The simplest row: a tertiary-colored **label** on the left and a primary-colored **value**
on the right (value is right-aligned and can wrap). Useful for detail / summary lists.

```swift
List1View(label: "Network", value: "Dash")
```

---

## List8View

File `Table List/List8View.swift`

A label ↔ value row with an optional round avatar before the value — for "who" rows, such as
the recipient on a payment confirmation. Generic over the avatar view, which the row lays out
in a fixed 24 × 24 frame and clips round; pass a view that fills its frame (a `resizable()`
image, a shape). The library does not load images itself.

```swift
List8View(label: "To", value: "username") {
    Image("avatar").resizable().scaledToFill()   // @ViewBuilder avatar
}

List8View(label: "To", value: "username")         // no avatar

List8View(label: "To", value: name) {             // only some recipients have one
    if let avatar { avatar.resizable().scaledToFill() }   // avatar: Image?
}
```

A builder that produces no view (an `if` without an `else`, `EmptyView()`) takes no space: the
row lays out as if it had no avatar. A view that is merely invisible (`Color.clear`) still takes
the 24 pt slot. For an avatar that is still loading, draw a placeholder instead of nothing, or
the value moves 32 pt left when the image arrives.

Both texts stay on one line. When they do not fit together they share the width, so the value
never disappears behind a long label. The value truncates in the middle by default
("alice-of…ments"), keeping the end of a username visible; pass `truncationMode: .tail` for a
display name ("Alexandra Kon…"). With an avatar, label and value are centred on it and
the row is 48 pt tall; without one it is the text's height plus 12 pt above and below.
VoiceOver reads the row as one element ("To, username") and skips the avatar.

Without an avatar it differs from `List1View` on purpose: the value keeps one line (truncating,
in the middle by default) and the row is one VoiceOver element. Use `List8View` for a recipient or other
identifier, `List1View` for a value that should wrap.
