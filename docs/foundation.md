# Foundation

Design tokens and primitives shared by every component. Files live in
`Sources/DashUIKit/Foundation/`.

---

## Colors

`Color+DashUI.swift` — file `Foundation/Color+DashUI.swift`

All theme colors are exposed through the `Color.dash` namespace (`DashColors` enum). Each
property maps to a **named color set in the asset catalog** (`Media.xcassets/Colors/…`),
so light/dark variants come from the assets — never hardcode hex.

```swift
Text("Hi")
    .foregroundStyle(Color.dash.primaryText)
    .background(Color.dash.secondaryBackground)
```

Token groups (see the source for the full list):

- **Text:** `primaryText`, `secondaryText`, `tertiaryText`, `whiteText`, `blueText`,
  `successText`, `errorText`
- **Background:** `primaryBackground`, `secondaryBackground`, `tertiaryBackground`,
  `blueBackground`
- **Buttons:** `buttonFilledBlue…`, `buttonFilledRed…`, `buttonTintedBlue/Red/Gray/White…`,
  `buttonStrokeGray…`, `buttonPlainBlue/Black/Red/White…`, `buttonFilledWhite…`
  (each has `…Background`, `…BackgroundDisabled`, `…Content`, `…ContentDisabled` where
  applicable). These back `DashButtonStyle`.
- **Component-specific:** `grabberFill`, `searchBackground`/`searchIcon`/…,
  `segmentControl…`, `select…`, `stepper…`, `switchTrackFillOn/Off…`, `textFieldCryptoAddress…`,
  `textFieldPlaceholder`, `toastBackground`/`toastText`, `toolbar…`, `topIntro…`, `bottomNavBackground`,
  `navBackButton`, `backgroundOverlay`, `listGiftCardNumberBackground`, `badgeBackground…`,
  `statusBarElements`, `shortcutBarBackground`
- **Raw tokens:** `blue` (+ `blueAlpha5…90`), `black`/`black1000Alpha5…90`/`black800/900`/`black800Alpha80`,
  `gray50…500` (+ alpha variants), `green`/`greenAlpha10`, `red`/`redAlpha5/10`,
  `white`/`whiteAlpha5…90`, `orange`, `yellow`, `lightBlue`, `purple`, `topper`, `uphold`
- **`shadow`** — the `Shadow` colorset (subtle on light, clear on dark);
  used by `MenuViewModifier`.

Adding a color: add the color set to the catalog, then add a matching
`static var … { dashAsset("AssetName") }` line. Do not introduce inline `Color(hex:)`.

---

## Typography

Files `Foundation/DashTextStyle.swift`, `Font+DashUI.swift`, `LineHeight+DashUI.swift`.

Two layers:

- **`Font.dash.*`** (`DashFonts`) — plain `Font` tokens (size + weight only).
- **`DashTextStyle`** — pairs a font token with its **design line height**. Apply both at
  once with the `.dashFont(_:)` view modifier.

```swift
Text(body).dashFont(.subhead)        // font (15 regular) + line height 20
Text(label).font(Font.dash.footnote) // just the font, when line height doesn't matter
```

Available styles (size / weight / line height), each present as both `Font.dash.X` and
`DashTextStyle.X`:

| Style | Size | Weight | Line height |
|---|---|---|---|
| `largeTitle` | 34 | bold | 41 |
| `title1` | 28 | bold | 34 |
| `title2` | 22 | bold | 28 |
| `title3` | 20 | bold | 25 |
| `title3Medium` | 20 | medium | 25 |
| `headline` | 17 | bold | 22 |
| `body` | 17 | regular | 22 |
| `callout` | 16 | regular | 21 |
| `calloutMedium` | 16 | semibold | 21 |
| `subhead` | 15 | regular | 20 |
| `subheadMedium` | 15 | medium | 20 |
| `footnote` | 13 | regular | 18 |
| `footnoteMedium` | 13 | medium | 18 |
| `caption1` | 12 | regular | 16 |
| `caption1Medium` | 12 | medium | 16 |
| `caption2` | 11 | regular | 13 |

`.dashLineHeight(size:lineHeight:)` (in `LineHeight+DashUI.swift`) is the lower-level
modifier `.dashFont` uses — it adds the leading that fixed-size system fonts otherwise
lack, keeping single lines vertically centered. Use `.dashFont` in normal code.

---

## Icons

File `Foundation/Image+DashUI.swift`.

`DashIconSource` abstracts where an icon comes from; render any source with `Image(dash:)`,
then apply your own `.resizable()`, sizing, and color.

```swift
public enum DashIconSource {
    case system(_ name: String)                       // SF Symbol
    case custom(_ name: String, bundle: Bundle? = nil) // asset-catalog image
    case uiImage(_ image: UIImage)                     // runtime UIImage
}

Image(dash: .system("info.circle"))
Image(dash: DashIcon.Menu.send.source)
    .resizable().scaledToFit().frame(width: 30, height: 30)
```

Every bundled image is a case of a `DashIcon` group (`Foundation/Icon_DashUI.swift`), whose
raw value is the imageset name: `DashIcon.Menu.send.source` is the `DashIconSource`,
`.image` the plain `Image`. Inside the library, use these cases rather than
`.custom(name, bundle:)`; CI rejects a package-bundle lookup whose name is not one literal.

Six bundled icons follow the reading direction and mirror in a right-to-left layout:
`DashIcon.NavigationBar.back`, `DashIcon.Menu.logout`, `DashIcon.Features.selectedList`,
`DashIcon.Menu.masternodeKeys` and `DashIcon.Menu.file` (their lines of text are flush with the
leading edge, the file's folded corner on the trailing side), and `DashIcon.Menu.addressBook`
(its spine on the leading side). Do not flip them again in the host. The other bundled icons are drawn the same in both directions, among them
`DashIcon.Transaction.mixing`, whose arrows stand for shuffling rather than a direction, and
`DashIcon.Menu.sendAddress`, a paper plane drawn the same way in every language, like the
system's send symbol.
`ChevronIcon` mirrors too: `.left` and `.right` swap in a right-to-left layout, so pass the
direction for a left-to-right layout and do not pick it from `layoutDirection`.

VoiceOver reads an image drawn with `Image(dash:)` on its own, a `.custom` one by its asset name;
inside a button that has text the image is not part of the label, except in a loading
`DashButton` without an `accessibilityLabel`, which reads its icons. Among others, the components
hide the icon that only decorates their text: the leading icon of `MenuItem`, `RadioButtonRow` and
`ConverterCard`, the `DashIconSource` icon of `SheetFeature`, the icon of `SystemMessageView`,
`Toast` and `ModalDialog`, the main `icon` of `TransactionView`, and the magnifying glass of
`SearchBar`, the success and error illustrations, and the glyph inside the bar's own buttons and
menu (`NavigationBarElement.button`, `NavigationBarCircleButton`, `NavigationBarCircleMenu`), which
carry the label. `NavigationBarElement.icon` and `NavigationBarCircleIcon` on their own stay
readable: a host button built from them gives itself an `accessibilityLabel`. `DashAmount`, the balance of
`DashBalanceView` and a `SwapAmountView` amount shown with the Dash logo read as one element, the
figure and its currency ("1.5 Dash"), instead of the figure and the symbol's asset name. Two icons can carry information of their own, so the host names them and they stay hidden
until it does: `TransactionView.secondaryIcon` through `secondaryIconAccessibilityLabel(_:)` and a
`MenuItem`'s `info` mark, `.round` or `.icon`, through `MenuItem.infoAccessibilityLabel(_:)`. Still read on their own:
`TransactionView.amountAccessorySystemImage`, an SF Symbol read by its system name, and an image you
pass in a view slot, such as the icon of `SheetFeature`'s view-builder initializer.

A `TransactionView` row reads as one element in its own order: top text, title, subtitle,
details, the named badge, the status text, the amount and the fiat value. Its icons are not read,
except a `secondaryIcon` the host named: neither `amountAccessorySystemImage` nor an `iconView`'s
own accessibility label reaches VoiceOver. So the text carries what they show: a row with
`amountSign: .none` names its direction in the title, and a row whose `iconView` is a contact's
avatar names the contact in the title or details.

An icon that is hidden, or inside a button with text, cannot say anything its text does not,
whatever its source: a `.uiImage` with an accessibility label of its own is silent too. Put the
severity of a `SystemMessageView` into its title or subtitle, the direction of a `TransactionView`
into its title, details or amount sign, and, in a `TransactionView` with an `action`, the status
its `secondaryIcon` shows into its details or status text. A row whose only text is an empty
`title` has no name for VoiceOver, and the switch of a `MenuItem` takes its name from `title`:
give them a title.

Many components accept a `DashIconSource?` directly (`DashButton.leadingIcon`,
`MenuItem.leadingIcon`, `RadioButtonRow.icon`, …).

Bundled custom assets (under `Media.xcassets/Icons & Illustrations/`) include nav icons
(`navigationbar-back/close/plus/info`), search icons, currency glyphs
(`icon_dash_currency`, `enter-amount-dash`, `chevron-down-currency-select`), checkbox
icons, text-field icons (`text-field-qr`, `text-field-scan-qr`, `text-field-clear`), menu icons
(`menu-send/receive`, `support`, …), explainer-sheet feature icons
(`feature-shield`, `feature-timer`, `feature-identity`, `feature-platform`, each
with a `-purple` variant where one exists), segmented-control arrows
(`segmented-control-receive/transfer/send`, each with a grey `-disabled` twin for
the unselected segment), system-message icons (`system-message-info-rect-small`,
`system-message-public`, `system-message-shield-small`, `system-message-timer-small`,
`system-message-unmixed-funds`, `system-message-username-change`,
`system-message-warning-triangle`), the vote thumb (`voting-thumb-up`), the list
filter glyph (`filter-s`), and illustrations
(`illustration-dash-dex`, `illustration-xmark`, `checkmark`,
`crowdnode.warning`).

---

## Bundle

File `Foundation/BundleToken.swift`.

`Bundle.dashUIKit` is a convenience alias for `Bundle.module`, used when loading custom
assets from the package bundle. For a bundled icon, `DashIcon` already does this with a
compile-checked name: `DashIcon.Menu.send.image` rather than `Image("menu-send", bundle: .dashUIKit)`.
