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
            .searchBarField: "searchbar-field",
            .addressFieldScan: "addressfield-scan",
            .addressFieldClear: "addressfield-clear",
            .addressFieldPaste: "addressfield-paste",
            .filterBarFilter: "filterbar-filter",
            .enterAmountMax: "enteramount-max",
            .enterAmountSwap: "enteramount-swap",
            .swapAmountCurrency: "swapamount-currency",
            .swapAmountSecondaryCurrency: "swapamount-secondary-currency",
            .converterCardSwap: "convertercard-swap",
            .numericKeyboardDelete: "numerickeyboard-delete",
            .numericKeyboardDecimal: "numerickeyboard-decimal",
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
            XCTAssertEqual(element.accessibilityIdentifier(""), element.accessibilityIdentifier, "\(element)")
        }
    }

    /// The public overload hands the host's identifier to the button it returns.
    func testTheButtonOverloadCarriesTheHostsIdentifier() {
        var named = "", unnamed = ""
        dump(NavigationBarElement.close.button(accessibilityIdentifier: "screen-close") {}, to: &named)
        dump(NavigationBarElement.close.button(accessibilityIdentifier: nil) {}, to: &unnamed)
        // Only the presence of the host's string: the fixed identifier is also the icon's
        // asset name, so it is in both dumps.
        XCTAssertTrue(named.contains("screen-close"))
        XCTAssertFalse(unnamed.contains("screen-close"))
    }

    /// Delete and the decimal separator, whose labels change with the language, are named;
    /// the digits are found by their labels.
    func testTheKeyboardNamesTheKeysWhoseLabelsChange() {
        for (locale, separator) in [(Locale(identifier: "en_US"), "."), (Locale(identifier: "de_DE"), ",")] {
            XCTAssertEqual(
                NumericKeyboardLocaleSupport.accessibilityIdentifier(forKey: separator, locale: locale),
                "numerickeyboard-decimal", locale.identifier)
            XCTAssertEqual(
                NumericKeyboardLocaleSupport.accessibilityIdentifier(
                    forKey: NumericKeyboardLocaleSupport.deleteKey, locale: locale),
                "numerickeyboard-delete", locale.identifier)
            for digit in (0...9).map(String.init) {
                XCTAssertNil(NumericKeyboardLocaleSupport.accessibilityIdentifier(forKey: digit, locale: locale), digit)
            }
        }
    }
}
