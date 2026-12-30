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

// MARK: - DualSwapAmountView

/// Thin wrapper around `SwapAmountView`'s animated dual-swap mode.
///
/// `SwapAmountView` renders two persistent rows in a `ZStack`:
/// - **A row** always shows `primaryAmount` / `primaryCurrency`.
/// - **B row** always shows `secondaryAmount` / `secondaryCurrency` (+ optional chevron).
///
/// When `isPrimarySelected` flips, both rows animate their `scaleEffect` and `offset`
/// simultaneously, producing a continuous grow-rise / shrink-fall effect without any font swap
/// or view recreation. The content in each row never changes — only the visual position does.
///
/// Tapping anywhere in the container (except the chevron) fires `onSwap`.
internal struct DualSwapAmountView: View {
    let primaryAmount: String
    let secondaryAmount: String
    let primaryCurrency: CurrencyOption
    let secondaryCurrency: CurrencyOption
    /// When `true`, primary amount occupies the large/top slot; when `false`, secondary does.
    let isPrimarySelected: Bool
    let isCurrencySelectorHidden: Bool
    /// Stands in for the B row's value when the amount is rejected.
    var secondaryErrorMessage: String? = nil
    let onSwap: () -> Void
    let onSelectCurrency: () -> Void
    let onPaste: (() -> Void)?

    var body: some View {
        SwapAmountView(
            amount: primaryAmount,
            symbol: primaryCurrency.symbol,
            secondaryText: secondaryAmount,
            showDashLogo: primaryCurrency == .dash,
            showCurrencyButton: false,
            onPaste: nil,
            secondarySymbol: secondaryCurrency.symbol,
            showSecondaryDashLogo: secondaryCurrency == .dash,
            showSecondaryCurrencyButton: !isCurrencySelectorHidden,
            secondaryErrorMessage: secondaryErrorMessage,
            onSecondaryCurrencyTap: onSelectCurrency,
            swapAnimationKey: isPrimarySelected
        )
        .currencySymbols(primary: primaryCurrency, secondary: secondaryCurrency)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { onSwap() }
        .dashPasteContextMenu(onPaste: onPaste)
        // The swap lives on a bare tap gesture, so VoiceOver gets an explicit
        // element: one button announcing both amounts, activated to swap. The
        // chevron button inside survives `.combine` as a custom action.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(accessibilityDescription))
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(Text(NSLocalizedString(
            "Switches which currency you enter the amount in",
            bundle: .module,
            comment: "DashUIKit"
        )))
        .accessibilityAction { onSwap() }
        // Its own, or the combined element takes the chevron's.
        .accessibilityIdentifier(ControlIdentifier.enterAmountSwap.rawValue)
    }

    /// Both amounts with their currency names, primary first.
    ///
    /// That is the logical order, not necessarily the visual one: the animated
    /// layout offsets the A and B rows past each other, so with
    /// `isPrimaryLarge == false` the secondary amount is the one drawn on top.
    /// Each amount carries its own currency name, so the announcement stays
    /// unambiguous either way.
    ///
    /// The B row's error message stands in for the secondary amount when present,
    /// mirroring what the view draws.
    private var accessibilityDescription: String {
        let primary = "\(primaryAmount.isEmpty ? "0" : primaryAmount) \(primaryCurrency.displayName)"
        let secondary: String
        if let secondaryErrorMessage {
            secondary = secondaryErrorMessage
        } else {
            secondary = "\(secondaryAmount.isEmpty ? "0" : secondaryAmount) \(secondaryCurrency.displayName)"
        }
        return "\(primary), \(secondary)"
    }
}

// MARK: - DualInputTypeSwitcher (internal)

/// Trailing vertical list of currency-code buttons; the selected entry is highlighted.
/// Fixed width matches `DualSwapLayout.sideColumnWidth` so it occupies its side column exactly.
internal struct DualInputTypeSwitcher: View {
    let codes: [String]
    let selected: String
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: DualSwapLayout.switcherItemSpacing) {
            ForEach(codes, id: \.self) { code in
                Button {
                    onSelect(code)
                } label: {
                    Text(code)
                        .dashFont(.caption2)
                        .foregroundStyle(
                            code == selected
                                ? Color.dash.primaryText
                                : Color.dash.primaryText.opacity(0.8)
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, DualSwapLayout.switcherHPadding)
                        .padding(.vertical, DualSwapLayout.switcherVPadding)
                        .frame(minHeight: DualSwapLayout.switcherItemHeight)
                        .background(
                            RoundedRectangle(cornerRadius: DualSwapLayout.switcherCornerRadius, style: .continuous)
                                .fill(code == selected ? Color.dash.black1000Alpha5 : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .disabled(code == selected)
            }
        }
        .frame(width: DualSwapLayout.sideColumnWidth, alignment: .trailing)
    }
}

// MARK: - Layout constants

/// Side-column widths and switcher styling.
/// Swap animation constants live in `SwapAnimLayout` (inside `SwapAmountView.swift`).
// Internal so EnterAmountView.dualSwapLayout can read sideColumnWidth.
enum DualSwapLayout {
    static let sideColumnWidth: CGFloat = 44

    static let switcherItemSpacing: CGFloat = 4
    static let switcherItemHeight: CGFloat = 24
    static let switcherCornerRadius: CGFloat = 7
    static let switcherHPadding: CGFloat = 6
    static let switcherVPadding: CGFloat = 3
}
