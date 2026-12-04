//
//  Created by Roman Chornyi
//  Copyright © 2026 Dash Core Group. All rights reserved.
//
//  Licensed under the MIT License (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  https://opensource.org/licenses/MIT
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

import SwiftUI

// MARK: - TransactionView

/// Transaction row: a leading icon (with an optional status badge in the bottom-trailing corner),
/// a title / time / optional detail line, and a trailing Dash amount (+ optional fiat). Pass
/// `action` to make the whole row a tappable button; omit it for a static row.
///
/// The amount is a raw duff value (`Int64`, 10⁸ per Dash) rendered via `DashAmount`, mirroring
/// `ConverterCardItem.dashBalance`. Icons are `DashIconSource` (asset in the DashUIKit bundle, an
/// SF Symbol, or a runtime `UIImage`); pass `iconView` for a custom / remotely-loaded main icon.
public struct TransactionView: View {

    private enum Layout {
        static let rowSpacing: CGFloat = 16
        static let iconSize: CGFloat = 30
        static let iconCornerRadius: CGFloat = 12
        static let badgeSize: CGFloat = 14
        static let badgeRing: CGFloat = 2
        static let vPadding: CGFloat = 12
        static let hPadding: CGFloat = 10
    }

    // Leading
    /// Static leading icon. Ignored when `iconView` is non-nil.
    public var icon: DashIconSource?
    /// Custom leading view (e.g. a remotely-loaded coin icon). Takes precedence over `icon`.
    public var iconView: AnyView?
    /// Small status badge pinned to the icon's bottom-trailing corner (e.g. processing / locked).
    /// VoiceOver reads it only by the label set with `secondaryIconAccessibilityLabel(_:)`.
    public var secondaryIcon: DashIconSource?
    /// What VoiceOver reads for `secondaryIcon`; `nil` hides the badge from VoiceOver.
    var secondaryIconLabel: Text?

    // Central
    /// Optional header above the title, e.g. a grouped-set count like "3 transactions".
    public var topText: String?
    public var title: String
    /// Secondary line, typically the time ("8:34 AM").
    public var subtitle: String?
    /// Optional extra state/detail line shown next to the subtitle.
    public var details: String?

    // Trailing
    /// Dash amount in duffs (10⁸ per Dash). Negative = outgoing.
    public var dashAmount: Int64
    public var amountSign: DashAmountSign
    /// Optional SF Symbol rendered immediately before the amount, in the secondary tone.
    /// Meant for rows whose amount carries no direction — e.g. a circulating-arrows glyph on a
    /// wallet-internal transfer shown with `amountSign: .none`.
    public var amountAccessorySystemImage: String?
    public var fiat: String?
    /// Short status shown immediately before the amount, e.g. "Locked" for a coinbase reward that
    /// has not matured yet. Rendered in the warning tone, since it qualifies the amount.
    public var trailingStatusText: String?

    /// When set, the whole row is a plain-styled button. `nil` renders a non-interactive row.
    public var action: (() -> Void)?

    public init(
        icon: DashIconSource? = nil,
        iconView: AnyView? = nil,
        secondaryIcon: DashIconSource? = nil,
        topText: String? = nil,
        title: String,
        subtitle: String? = nil,
        details: String? = nil,
        dashAmount: Int64 = 0,
        amountSign: DashAmountSign = .negativeOnly,
        amountAccessorySystemImage: String? = nil,
        fiat: String? = nil,
        trailingStatusText: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.iconView = iconView
        self.secondaryIcon = secondaryIcon
        self.topText = topText
        self.title = title
        self.subtitle = subtitle
        self.details = details
        self.dashAmount = dashAmount
        self.amountSign = amountSign
        self.amountAccessorySystemImage = amountAccessorySystemImage
        self.fiat = fiat
        self.trailingStatusText = trailingStatusText
        self.action = action
    }

    public var body: some View {
        if let action {
            Button(action: action) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var content: some View {
        HStack(spacing: Layout.rowSpacing) {
            iconWrap
            infoWrap
        }
        .padding(.vertical, Layout.vPadding)
        .padding(.horizontal, Layout.hPadding)
        .contentShape(Rectangle())
        // One element read in the row's order. Left to its children, VoiceOver reads them by
        // position, and the vertically centered amount comes before the title.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    /// The row as VoiceOver reads it: "Received, 8:34 AM, Processing, -1.5 Dash, $ 0.34". The
    /// icons are left out, except a `secondaryIcon` the host named.
    var accessibilitySummary: Text {
        var parts: [Text] = []
        if let topText { parts.append(Text(verbatim: topText)) }
        parts.append(Text(verbatim: title))
        if let subtitle { parts.append(Text(verbatim: subtitle)) }
        if let details { parts.append(Text(verbatim: details)) }
        if secondaryIcon != nil, let secondaryIconLabel { parts.append(secondaryIconLabel) }
        if let trailingStatusText { parts.append(Text(verbatim: trailingStatusText)) }
        parts.append(Text(verbatim: DashAmount(amount: dashAmount, sign: amountSign).accessibilityText))
        if let fiat { parts.append(Text(verbatim: fiat)) }
        return parts.dropFirst().reduce(parts[0]) { $0 + Text(verbatim: ", ") + $1 }
    }

    // MARK: - Icon

    private var iconWrap: some View {
        mainIcon
            .frame(width: Layout.iconSize, height: Layout.iconSize)
            .clipShape(RoundedRectangle(cornerRadius: Layout.iconCornerRadius, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                secondaryBadge
                    .offset(x: 3, y: 3)
            }
    }

    @ViewBuilder
    private var secondaryBadge: some View {
        if let secondaryIcon {
            Image(dash: secondaryIcon)
                .resizable()
                .scaledToFit()
                .frame(width: Layout.badgeSize, height: Layout.badgeSize)
                .padding(Layout.badgeRing)
                .background(Circle().fill(Color.dash.secondaryBackground))
                // Nudge the badge to sit on the icon's corner.
                .offset(x: Layout.badgeRing, y: Layout.badgeRing)
                // Without a label VoiceOver would read the asset's name.
                .accessibilityHidden(secondaryIconLabel == nil)
                .accessibilityLabel(secondaryIconLabel ?? Text(verbatim: ""))
        }
    }

    @ViewBuilder
    private var mainIcon: some View {
        if let iconView {
            iconView
        } else if let icon {
            Image(dash: icon)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Color.clear
        }
    }

    // MARK: - Info

    private var infoWrap: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let topText {
                Text(topText)
                    .dashFont(.footnote)
                    .foregroundStyle(Color.dash.secondaryText)
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .dashFont(.footnoteMedium)
                        .foregroundStyle(Color.dash.primaryText)

                    HStack(spacing: 8) {
                        if let subtitle {
                            Text(subtitle)
                                .dashFont(.footnote)
                                .foregroundStyle(Color.dash.secondaryText)
                        }

                        // Badge
                        if let details {
                            HStack(spacing: 2) {
                                Text(details)
                                    .dashFont(.caption1Medium)
                                    .foregroundStyle(Color.dash.blueText)
                            }
                            .padding(.horizontal, 4)
                            .background(Color.dash.blueAlpha10)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                trailingAmount
            }
        }
    }

    private var trailingAmount: some View {
        VStack(alignment: .trailing, spacing: 1) {
            HStack(spacing: 4) {
                if let trailingStatusText {
                    Text(trailingStatusText)
                        .dashFont(.caption1Medium)
                        .foregroundStyle(Color.dash.orange)
                }

                if let amountAccessorySystemImage {
                    Image(systemName: amountAccessorySystemImage)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.dash.secondaryText)
                }

                DashAmount(amount: dashAmount, sign: amountSign)
                    .foregroundStyle(Color.dash.primaryText)
            }

            if let fiat {
                Text(fiat)
                    .dashFont(.footnote)
                    .foregroundStyle(Color.dash.secondaryText)
            }
        }
    }
}

// MARK: - Previews

#if DEBUG

#Preview("Received") {
    TransactionView(
        icon: .system("arrow.down.circle.fill"),
        title: "Received",
        subtitle: "8:34 AM",
        dashAmount: 6_791_000,
        amountSign: .always,
        fiat: "$ 1.87"
    )
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#Preview("Sent + badge") {
    TransactionView(
        icon: .system("arrow.up.circle.fill"),
        secondaryIcon: .system("clock.fill"),
        title: "Sent",
        subtitle: "8:34 AM",
        details: "Processing",
        dashAmount: -1_250_000,
        amountSign: .negativeOnly,
        fiat: "$ 0.34"
    )
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#Preview("Badge with a VoiceOver label") {
    TransactionView(
        icon: .system("arrow.left.arrow.right.circle.fill"),
        secondaryIcon: DashIcon.AdditionalInfo.error.source,
        title: "Converted · USDT/DASH",
        subtitle: "8:34 AM",
        dashAmount: 150_000_000,
        amountSign: .always,
        fiat: "150 USDT"
    )
    .secondaryIconAccessibilityLabel(Text(verbatim: "Failed"))
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#Preview("Grouped set") {
    TransactionView(
        icon: .system("circle.grid.2x2.fill"),
        topText: "3 transactions",
        title: "Mixing Transactions",
        subtitle: "8:34 AM",
        dashAmount: 50_000_000,
        amountSign: .none
    )
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#Preview("Internal transfer — amount accessory") {
    TransactionView(
        icon: .system("arrow.forward.circle.fill"),
        title: "Internal Transfer",
        subtitle: "8:34 AM",
        dashAmount: 200_000_000,
        amountSign: .none,
        amountAccessorySystemImage: "arrow.triangle.2.circlepath",
        fiat: "$ 55.00"
    )
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#Preview("Locked reward") {
    TransactionView(
        icon: DashIcon.Transaction.mining.source,
        title: "Reward",
        subtitle: "8:34 AM",
        dashAmount: 250_000_000,
        amountSign: .always,
        fiat: "$ 68.75",
        trailingStatusText: "Locked"
    )
    .padding(.horizontal)
    .background(Color.dash.primaryBackground)
}

#endif

public extension TransactionView {
    /// What VoiceOver reads for `secondaryIcon` ("Pending", "Failed"): the badge's meaning, which
    /// only the host knows. A `Text`, localized by the host like a `Button` title. Without it the
    /// badge is hidden from VoiceOver; put its meaning in `details` instead.
    func secondaryIconAccessibilityLabel(_ label: Text) -> Self {
        var copy = self
        copy.secondaryIconLabel = label
        return copy
    }
}
