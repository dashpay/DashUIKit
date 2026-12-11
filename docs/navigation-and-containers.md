# Navigation & containers

Structural chrome — nav bars, bottom sheets, and card styling.

---

## NavigationBar

File `Components/NavigationBar.swift`

A custom three-slot top bar: **leading**, **central**, **trailing**, each a
`@ViewBuilder`. A small `Layout` places the leading slot at the left edge and the
trailing slot at the right, 20pt in, and centres the central slot over the full width
(so a long title stays centered regardless of side content). Each slot is measured as
one row, so two buttons in one slot count as their combined width.

The central slot is inset on both sides by the wider side slot plus the 20pt edge
padding and a 10pt gap. Text there is one line by default and ends in an ellipsis
before it reaches either control; a host's own `.lineLimit` still wins, and non-Text
content is only offered the narrower width. With no side slots the central slot spans
the full width, so content that pads itself (a search field, a segmented control) keeps
its own margins. Min height 74.

```swift
NavigationBar(
    leading: { NavigationBarElement.back.button { dismiss() } },
    central: {
        Text("Title")
            .dashFont(.subheadMedium)
            .foregroundStyle(Color.dash.primaryText)
    },
    trailing: { NavigationBarElement.info.button { showInfo() } }
)
```

Convenience initializers let you omit any slot (e.g. only `leading`, or `central` +
`trailing`) via `EmptyView` specializations.

**`NavigationBarElement`** — bundled icon buttons backed by the nav assets:
`.back`, `.close`, `.plus`, `.info`. Each provides:

- `.icon` — the element as drawn. `.back`, `.close` and `.plus` are a vector glyph
  (`Color.dash.toolbarRoundContent`) centred in a 34×34 circle with a 1.5pt
  `Color.dash.toolbarRoundBorder` stroke, so both adapt to light/dark mode.
  `.info` is a self-contained 24×24 icon. The `.back` glyph mirrors in a right-to-left layout.
- `.button(action:)` — the icon as a button. The touch area is 44pt tall and at least 44pt wide
  for hit testing, while the element keeps its hug width in layout (so a circle stays on the
  bar's 20pt inset). Press animation: scale 0.88 + opacity 0.7; dimmed to 0.35 opacity while
  `.disabled(true)`. VoiceOver reads its label ("Back", "Close", "Add", "Info"); UI tests find it
  by its accessibility identifier (`navigationbar-back`, `navigationbar-close`,
  `navigationbar-plus`, `navigationbar-info`), which does not change with the language:
  `app.buttons["navigationbar-back"]` in XCUITest, `id: "navigationbar-back"` in Maestro (its
  `text:` selector matches the label). An identifier set on an ancestor that is not an
  accessibility container (a host's header `HStack`, the `NavigationBar`) can replace the button's;
  add `.accessibilityElement(children: .contain)` to that ancestor. The bare `.icon` carries no
  identifier.
  `BottomSheet`'s header back and close buttons are these buttons, so they carry the same
  identifiers. `NavigationBarCircleButton` and `NavigationBarCircleMenu` carry none: give
  them your own with `.accessibilityIdentifier(_:)`.
- `.button(accessibilityIdentifier:action:)` — the same button with your identifier in place of
  the fixed one, for a screen that shows two of the same element: name the close button of a
  screen that a `BottomSheet` with its own close can cover, and each has one match. `nil` or an
  empty string keeps the fixed identifier. An `.accessibilityIdentifier(_:)` on the returned view replaces the
  fixed one as well, as on any ancestor (above); the parameter says so at the call.

### Custom circle actions

For a bar action with no bundled element, use the same token circle with your own icon. All
three take a `DashIconSource`: an SF Symbol (`.system`) is set in `Font.dash.subheadMedium`;
a `.custom` / `.uiImage` asset renders at its own size, so draw it for a 34pt circle. A `.custom`
asset that points along the reading direction mirrors only if its image set declares a
`language-direction`.
`accessibilityLabel` is a `Text`, so `Text("Refresh")` is looked up in the host's string table
like a SwiftUI `Button` title (`Text(verbatim:)` for an already-localized string).

File `Components/NavigationBarCircleButton.swift` — **`NavigationBarCircleButton(_:accessibilityLabel:action:)`**,
a bar button with the same touch area, press animation and disabled dimming as
`NavigationBarElement.button(action:)`:

```swift
NavigationBarCircleButton(.system("arrow.clockwise"), accessibilityLabel: Text("Refresh"), action: reload)
    .disabled(isReloading)
```

Each element's hit area is widened to at least 44pt beyond its 34pt circle (5pt per side), so
put adjacent bar buttons **at least 10pt apart** (`HStack(spacing: 10)`) or the hit areas
overlap and a tap between them goes to the later one.

File `Components/NavigationBarCircleMenu.swift` — **`NavigationBarCircleMenu(_:accessibilityLabel:content:)`**,
a `Menu` with the circle as its label (e.g. a ⋯ overflow). It uses the bar's button style, so its press
animation and disabled dimming match the circle buttons:

```swift
NavigationBarCircleMenu(.system("ellipsis"), accessibilityLabel: Text("More")) {
    Button("Select") { startSelecting() }
}
```

File `Components/NavigationBarCircleIcon.swift` — **`NavigationBarCircleIcon(_:)`**, the circle on its
own (34×34, 1.5pt `toolbarRoundBorder` stroke, `toolbarRoundContent` tint, the whole circle
hit-testable). `.back` / `.close` / `.plus` draw through it; reach for it only to build
something the two above don't cover.

---

## TopIntroView

File `Components/TopIntro/TopIntroView.swift`

A lightweight top-of-screen intro block: title plus up to two description lines, laid
out as a leading-aligned text stack with extra trailing padding so it breathes beside
actions or safe areas.

```swift
TopIntroView(
    title: "Confirm details",
    mainDescription: "Review the amount before continuing.",
    secondaryDescription: "You can always go back and edit it."
)
```

Use it for screen headers that sit above the main content rather than inside a nav bar.

- `init(title:mainDescription:secondaryDescription:)` — both descriptions in `primaryText`.
- `init(title:mainDescription:secondaryDescription:descriptionColor:)` — both descriptions in
  `descriptionColor`, a `Color.dash` text token so the intro stays on the design palette.

The title is always `primaryText`:

```swift
TopIntroView(
    title: "Username Voting",
    mainDescription: "As a masternode owner you can vote to approve requested usernames…",
    descriptionColor: .dash.secondaryText
)
```

---

## BottomSheet

File `Components/BottomSheet/BottomSheet.swift`

Sheet chrome to put **inside** a SwiftUI `.sheet { }`: a grabber, a `NavigationBar` header
(optional back button + title + close), and your content. Two height modes.

The grabber is pinned to the sheet's top edge and drawn over the header, so the
`NavigationBar` starts flush with the top. A sheet with no header keeps an 18pt strip
clear for the grabber instead.

```swift
.sheet(isPresented: $isPresented) {
    BottomSheet(
        title: "Details",
        showBackButton: $showBack,            // Binding<Bool>
        onBackButtonPressed: { /* pop */ },
        isDismissalEnabled: $canDismiss,       // close + swipe; true by default
        showsCloseButton: true,                // true by default
        onClose: { /* custom close action */ },
        fillsHeight: true,                    // greedy: fills the sheet
        background: .dash.primaryBackground   // fill behind grabber, header and content
    ) {
        MyContent()
    }
}
```

- **`fillsHeight: true`** (default) — content fills the sheet; pair with an explicit detent
  (`.large` / `.medium` / `.height`). The content stops above the home indicator and the
  `background` runs under it; a text field near the bottom rises with the keyboard.
- **`fillsHeight: false`** — natural height; pair with `.selfSizingSheet(…)` so the sheet
  snaps to its content.

The header's back and close buttons carry the fixed identifiers `navigationbar-back` and
`navigationbar-close`. When one sheet is presented over another, name the inner sheet's buttons
with `.bottomSheetHeaderIdentifiers(back:close:)`, so each identifier has one match in a UI test.
It reaches a sheet built by `BottomSheet.selfSizing(…)` as well. A button you do not name keeps a
name set further up, or its fixed identifier. The names stop at the sheet, so one presented from its
content keeps its own:

```swift
.sheet(isPresented: $showsDetails) {
    BottomSheet.selfSizing(title: "Details", showBackButton: .constant(false)) { details }
        .bottomSheetHeaderIdentifiers(close: "details-close")
}
```

The names pass through SwiftUI's `.sheet` and `.fullScreenCover`, not into a `BottomSheet` that a
UIKit controller presents in a `UIHostingController`; apply the modifier inside the hosted view.

The content sits directly in the sheet: `BottomSheet` provides no navigation container, so a
`NavigationLink` in the content does not push, and a UIKit view controller wrapped in the
content has no `navigationController`. A sheet that moves between screens keeps the route in
the host's state and drives the header's back button. Keep the list in the hierarchy under the
detail if going back should return to the same scroll position:

```swift
@State private var opened: Item?

BottomSheet(
    showBackButton: .constant(opened != nil),
    onBackButtonPressed: { opened = nil }
) {
    ZStack {
        ItemList { opened = $0 }
            .allowsHitTesting(opened == nil)
            .accessibilityHidden(opened != nil)

        if let item = opened {
            ItemDetail(item: item)
                // Fills the sheet and is opaque, so it covers the list. Use the
                // colour passed as the sheet's `background` (here the default).
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.dash.primaryBackground)
                // VoiceOver's escape gesture goes back, as a pop would.
                .accessibilityAction(.escape) { opened = nil }
        }
    }
}
```

A navigation push also announced the new screen to VoiceOver and returned focus to the row on
back. The snippet does neither; a host that wants them posts
`AccessibilityNotification.ScreenChanged().post()` after opening and moves focus back with
`@AccessibilityFocusState`.

`isDismissalEnabled` says whether the sheet may dismiss **itself**: it blocks the
interactive swipe and the close button's default `dismiss()`. The binding is dynamic, so a
host can lock the sheet while signing or broadcasting and restore it afterward — and
because the flag is passed to the modifier rather than switching between two view trees,
flipping it leaves the content, and every piece of `@State` inside it, untouched.

It does not silence `onClose`. A host that took the close action over keeps it, which is
how "the swipe is blocked, but closing asks for confirmation" is expressed:

```swift
BottomSheet(
    title: "Edit note",
    showBackButton: $showBack,
    isDismissalEnabled: .constant(false),   // swipe is blocked
    onClose: { showsDiscardAlert = true }   // …the button still reaches the host
) { … }
```

The close button goes inert on its own when a tap would do nothing — dismissal disabled and
no `onClose` — and `isCloseButtonEnabled: false` takes it away outright. An inert button is
visibly dimmed and exposes the disabled accessibility trait. Use `showsCloseButton: false`
when the sheet should have no close affordance at all.

Swipe blocking uses `interactiveDismissDisabled`.

`onClose` covers the **close button only**: an interactive swipe dismisses the sheet
without calling it. A host that has to hear about every dismissal should also pass
`onDismiss:` to the presenting `.sheet`.

All of these options preserve the existing behavior when omitted.

### Self-sizing

Prefer the `BottomSheet.selfSizing(…)` factory, which guarantees `fillsHeight: false` and
the modifier are applied together:

```swift
.sheet(isPresented: $isPresented) {
    BottomSheet.selfSizing(
        title: "Quick action",
        showBackButton: .constant(false),
        fallback: 240,            // height before first measurement (avoids .medium flash)
        maxHeightFraction: 0.95,  // cap at 95% of window height (clip taller → use ScrollView)
        background: .dash.secondaryBackground, // also fills the home-indicator strip
        cornerRadius: 24,         // below iOS 26; iOS 26+ keeps system corners
        animatesHeightChanges: true // optional: animate height changes after the first
    ) {
        MyContent()
    }
}
```

`.selfSizingSheet(…)` (a `View` extension) measures the wrapped content directly via a
`GeometryReader` and drives `presentationDetents(_:selection:)` with a height detent: the
measured height capped at `maxHeightFraction`, or `fallback` (`.medium` when there is none)
before the first measurement. The measured content must have a finite intrinsic height (no
greedy `Spacer`/`maxHeight: .infinity`), or the measurement is wrong.
`BottomSheetHeightPreferenceKey` is exposed for advanced cases.

Both `BottomSheet.selfSizing(…)` and `.selfSizingSheet(…)` have an overload that takes
`animatesHeightChanges:`, for content that switches in place between views of different
heights — a preset list and a keypad or a calendar. With `true`, after a change of the
measured height (exceptions below) the sheet's top edge moves to the new height instead of
jumping once the new content is measured.

- The edge moves with the system sheet spring. To move it, the sheet briefly offers both
  the old and the new height as detents and selects the new one; the old one is dropped
  right after.
- The first measurement replaces `fallback` (or `.medium` when there is none) without
  animation.
- The content stays at the top edge of the sheet, whether it grew or shrank, while the edge
  catches up and at any other time the sheet is shorter than the content: content taller
  than the cap is clipped at the bottom, and when the keyboard shrinks the sheet, what it
  covers is at the bottom (without `animatesHeightChanges` the content is centred).
- With Reduce Motion on, the new height is applied without animation and the edge jumps to
  it; the content is still held at the top edge.
- A change that leaves the capped detent where it is (both heights at or above the
  `maxHeightFraction` cap) is not animated.
- Limit: if the content reports a provisional height while the sheet is being presented
  and then the settled one, the second step counts as a change and can animate.

Without `animatesHeightChanges` (or with `false`) the sheet adds no animation of its own to a
height change: the edge jumps to the new height, and the content keeps its default placement.

`background` fills the sheet **and** its presentation. The measured height excludes the
home-indicator inset that `presentationDetents([.height])` adds back, so that strip lies
outside the sheet's own stack — without the presentation fill it shows the system
background as a pale band along the bottom edge, whatever the content is styled with.

## SheetFeature

File `Components/BottomSheet/SheetFeature.swift` · public

One "here is what this gives you" line for a `BottomSheet`: an icon beside a name and a
sentence. Stack several to describe what a feature unlocks.

```swift
SheetFeature(
    title: "Identity",
    description: "Register a username and be paid by name instead of an address.",
    icon: DashIcon.Features.identity.source,
    iconColor: Color.dash.purple)                            // omit to keep the asset's own colours

SheetFeature(title: "Custom", description: "…") {            // or any view in the slot
    Circle().fill(Color.dash.blueAlpha10)
}
```

The icon slot is a `ViewBuilder`, not a `DashIconSource`, because the leading mark is not
always an image — a badge or a coloured container belongs there too. It is framed to 40×40
so a column of features stays aligned whatever each row puts in it. The convenience initializer takes an optional `iconColor`: given one, the asset is drawn
as a template in that colour; omitted, it renders as authored — the only way an icon with
more than one colour keeps them, since a template flattens everything to a single tint.

---

## FilterBar

File `Components/FilterBar.swift`

The bottom bar of a filtered list: a 30pt filled-blue round button with the `filter-s` icon (`DashIcon.Common.filterS`),
and a centred two-line caption, "Filtered by" over the active filter. Tapping the button or
the caption calls `action`.

```swift
List { … }
    .safeAreaInset(edge: .bottom) {
        FilterBar(value: sortName,
                  replacement: toastMessage.map { Toast(style: .success, message: $0) }) {
            showFilters = true
        }
    }
```

- `FilterBar<Replacement: View>`: `init(value: String, title: String? = nil, filterAccessibilityLabel: String? = nil, replacement: Replacement?, action: @escaping () -> Void)`
- `init(value: String, title: String? = nil, filterAccessibilityLabel: String? = nil, action: @escaping () -> Void)` — no replacement.

`value` should not be empty. `title` replaces "Filtered by" (DashUIKit ships no translations, so a
localized host passes its own), and `filterAccessibilityLabel` replaces "Filters".

Layout: three columns, 40pt | flexible | 40pt, with 14pt gaps and 20pt side padding, in a
50pt row (the filter button's tap target is 44pt tall) plus 4pt on top, on
`secondaryBackground`. The caption is `.caption1`,
"Filtered by" in `tertiaryText` and the value in `primaryText`, each on one line, cut at the tail.
The bar adds no home-indicator space: in `.safeAreaInset(edge: .bottom)` the system inset
provides it.

`replacement` is shown in the centre column in place of the caption while it is non-nil, with a
fade, so a confirming `Toast` and the caption never overlap. To fade one toast into the next, give
each its own `.id` and change it inside `withAnimation`; otherwise the text swaps in place.

The replacement gets the caption's 44pt row, is clipped to it and takes no taps outside it, so the
bar keeps its height whatever is passed. The bar sets a one-line default for every `Text` in it
(`.lineLimit(1)`, shrinking to 85% — 11pt for a toast — before it is cut at the tail), which a
replacement's own `.lineLimit` overrides: keep a toast's message short, with what matters first. A
custom replacement must fit the 44pt row itself. Announcing a toast to VoiceOver stays
the host's job, as for any `Toast` (see [Feedback](feedback.md#toast)).

VoiceOver, Switch Control and Full Keyboard Access reach the bar through one button, "Filters",
whose value is the caption (title, then value); the caption's own tap area is hidden from them,
being the same action. UI tests find that button by its accessibility identifier,
`filterbar-filter`. The replacement keeps its own element.

---

## MenuViewModifier

File `ViewModifiers/MenuViewModifier.swift`

Card chrome: inner padding, a rounded (radius 20, continuous) `secondaryBackground` fill,
and a soft DS shadow. Use it to wrap grouped content (e.g. a stack of `MenuItem`s) into a
floating card.

```swift
VStack(spacing: 0) { /* rows */ }
    .modifier(MenuViewModifier(shadowRadius: 10, innerPadding: 6))
```

The shadow uses `Color.dash.shadow`, the `Shadow` colorset (subtle on light, clear on dark).
