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

// MARK: - ConverterArrowBadge

/// The arrow badge centered on the seam between the two `ConverterCard` rows.
///
/// - `onSwap == nil` → static `arrow-down` icon, non-interactive.
/// - `onSwap != nil` → tappable `diagonal-up-down` button that rotates 180° on each tap and fires
///   the swap action.
struct ConverterArrowBadge: View {
    let onSwap: (() -> Void)?
    @State private var rotation: Double = 0

    var body: some View {
        Group {
            if let onSwap {
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { rotation += 180 }
                    onSwap()
                } label: {
                    badge(icon: .diagonalUpDown, iconRotation: rotation)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(NSLocalizedString("Swap direction", bundle: .module, comment: "DashUIKit")))
                .accessibilityIdentifier(ControlIdentifier.converterCardSwap.rawValue)
            } else {
                // Decorative — the card's row order already conveys the direction,
                // and without this the icon announces its asset name.
                badge(icon: .arrowDown, iconRotation: 0)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 35)
        .padding(.horizontal, 10)
    }

    /// The icon turned clockwise by `degrees` in every layout direction. Internal for tests.
    func turnedIcon(_ icon: DashIcon.Common, by degrees: Double) -> some View {
        icon.image
            .rotationEffect(.degrees(degrees))
            // Right-to-left negates the rotation, and the badge would turn the other way.
            .environment(\.layoutDirection, .leftToRight)
    }

    private func badge(icon: DashIcon.Common, iconRotation: Double) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.dash.secondaryBackground)
            .frame(width: 35, height: 35)
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.dash.primaryBackground, lineWidth: 5)
            }
            .overlay {
                turnedIcon(icon, by: iconRotation)
            }
    }
}
