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

import XCTest
@testable import DashUIKit

final class ControlIdentifierTests: XCTestCase {

    /// Host UI tests look the controls up by these identifiers, so they are spelled out here
    /// rather than read back from the enum.
    func testIdentifiersAreTheDocumentedOnes() {
        let documented: [ControlIdentifier: String] = [
            .toastClose: "toast-close",
            .systemMessageClose: "systemmessage-close",
            .searchBarClear: "searchbar-clear",
            .searchBarCancel: "searchbar-cancel",
            .addressFieldScan: "addressfield-scan",
            .addressFieldClear: "addressfield-clear",
            .addressFieldPaste: "addressfield-paste",
            .filterBarFilter: "filterbar-filter",
            .enterAmountMax: "enteramount-max",
            .enterAmountSwap: "enteramount-swap",
            .swapAmountCurrency: "swapamount-currency",
            .swapAmountSecondaryCurrency: "swapamount-secondary-currency",
            .converterCardSwap: "convertercard-swap",
        ]
        XCTAssertEqual(Set(documented.keys), Set(ControlIdentifier.allCases))
        for (control, identifier) in documented {
            XCTAssertEqual(control.rawValue, identifier, "\(control)")
        }
    }

    func testIdentifiersAreUniqueAcrossTheLibrary() {
        let all = ControlIdentifier.allCases.map(\.rawValue)
            + NavigationBarElement.allCases.map(\.accessibilityIdentifier)
        XCTAssertEqual(Set(all).count, all.count)
    }

    /// A host that shows two of the same bar button names one of them; without a name the
    /// button keeps the fixed identifier.
    func testANavigationBarButtonTakesTheHostsIdentifier() {
        for element in NavigationBarElement.allCases {
            XCTAssertEqual(element.accessibilityIdentifier(nil), element.accessibilityIdentifier, "\(element)")
            XCTAssertEqual(element.accessibilityIdentifier("screen-close"), "screen-close", "\(element)")
        }
    }
}
