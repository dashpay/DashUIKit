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

@MainActor
final class AddressFieldViewAccessibilityTests: XCTestCase {

    private func make() -> AddressFieldView<EmptyView> {
        AddressFieldView(text: .constant(""), label: "BTC address", placeholder: "Enter", hasError: false, onScanQR: {})
    }

    func testTheFieldHasNoIdentifierOfItsOwnUnlessTheHostSetsOne() {
        XCTAssertNil(make().fieldIdentifier)
    }

    func testTheHostIdentifiesTheField() {
        XCTAssertEqual(make().fieldIdentifier("sell_address").fieldIdentifier, "sell_address")
    }

    func testTheLastIdentifierWins() {
        XCTAssertEqual(make().fieldIdentifier("first").fieldIdentifier("second").fieldIdentifier, "second")
    }

    func testTheFieldWrapsUnlessTheHostAsksForOneLine() {
        XCTAssertFalse(make().isSingleLine)
        XCTAssertTrue(make().singleLine().isSingleLine)
    }

    func testOneLineKeepsTheFieldIdentifier() {
        let field = make().fieldIdentifier("username").singleLine()
        XCTAssertTrue(field.isSingleLine)
        XCTAssertEqual(field.fieldIdentifier, "username")
    }

    func testSettingTheIdentifierLeavesTheOriginalViewUnchanged() {
        let field = make()
        _ = field.fieldIdentifier("sell_address")
        XCTAssertNil(field.fieldIdentifier)
    }
}
#endif
