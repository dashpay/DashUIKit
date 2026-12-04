//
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

#if canImport(UIKit)
import SwiftUI
import XCTest
@testable import DashUIKit

/// What the components hand VoiceOver. A unit test cannot read SwiftUI's accessibility tree, so
/// these pin the values the views read it from: the spoken amount, and the badge and info labels
/// whose absence keeps the icon hidden.
@MainActor
final class VoiceOverLabelTests: XCTestCase {

    func testAnAmountIsSpokenWithItsSignAndCurrency() {
        let figure = DashAmountFormat.string(forDuffs: 150_000_000,
                                             maximumFractionDigits: DashAmountFormat.defaultMaximumFractionDigits)
        XCTAssertEqual(DashAmount(amount: -150_000_000).accessibilityText, "-\(figure) Dash")
        XCTAssertEqual(DashAmount(amount: 150_000_000, sign: .always).accessibilityText, "+\(figure) Dash")
        XCTAssertEqual(DashAmount(amount: 150_000_000, sign: .none).accessibilityText, "\(figure) Dash")
        XCTAssertEqual(DashAmount(amount: -150_000_000, sign: .none).accessibilityText, "\(figure) Dash")
        // DashBalanceView and SwapAmountView speak a host-formatted figure the same way.
        XCTAssertEqual(DashAmount.spokenAmount("1.5"), "1.5 Dash")
    }

    func testABadgeIsUnnamedUntilTheHostNamesIt() {
        let row = TransactionView(icon: DashIcon.Transaction.received.source,
                                  secondaryIcon: DashIcon.Transaction.error.source,
                                  title: "Received", dashAmount: 150_000_000)
        XCTAssertNil(row.secondaryIconLabel)
        XCTAssertEqual(row.secondaryIconAccessibilityLabel(Text(verbatim: "Failed")).secondaryIconLabel,
                       Text(verbatim: "Failed"))
    }

    /// The row reads in its own order, title first, whatever the layout puts higher on screen.
    func testATransactionRowReadsTitleFirstAndTheAmountLast() {
        let figure = DashAmountFormat.string(forDuffs: 150_000_000,
                                             maximumFractionDigits: DashAmountFormat.defaultMaximumFractionDigits)
        let row = TransactionView(icon: DashIcon.Transaction.received.source,
                                  secondaryIcon: DashIcon.Transaction.error.source,
                                  title: "Converted", subtitle: "8:34 AM", details: "Processing",
                                  dashAmount: -150_000_000, fiat: "$ 40", trailingStatusText: "Locked")
        XCTAssertEqual(row.accessibilitySummary, joined(["Converted", "8:34 AM", "Processing", "Locked", "-\(figure) Dash", "$ 40"]))

        let named = row.secondaryIconAccessibilityLabel(Text(verbatim: "Failed"))
        XCTAssertEqual(named.accessibilitySummary,
                       joined(["Converted", "8:34 AM", "Processing", "Failed", "Locked", "-\(figure) Dash", "$ 40"]))

        let bare = TransactionView(icon: DashIcon.Transaction.received.source, title: "Received", dashAmount: 150_000_000)
        XCTAssertEqual(bare.accessibilitySummary, joined(["Received", "\(figure) Dash"]))
    }

    private func joined(_ parts: [String]) -> Text {
        let texts = parts.map { Text(verbatim: $0) }
        return texts.dropFirst().reduce(texts[0]) { $0 + Text(verbatim: ", ") + $1 }
    }

    func testEveryInfoMarkIsUnnamedUntilTheHostNamesIt() {
        for info in [MenuItemInfo.icon(DashIcon.Menu.masternodeKeys.source), .round(color: Color.dash.gray300Alpha70)] {
            let item = MenuItem(title: "Keys", info: info)
            XCTAssertNil(item.infoLabel)
            XCTAssertEqual(item.infoAccessibilityLabel(Text(verbatim: "Has keys")).infoLabel, Text(verbatim: "Has keys"))
        }
    }
}
#endif
