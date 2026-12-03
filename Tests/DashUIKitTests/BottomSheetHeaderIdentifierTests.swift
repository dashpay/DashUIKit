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
import XCTest
@testable import DashUIKit

final class BottomSheetHeaderIdentifierTests: XCTestCase {

    /// Each name goes to its own button; a missing one keeps the button's fixed identifier.
    func testEachButtonTakesItsOwnName() {
        let named = BottomSheet<EmptyView>.headerIdentifiers(back: "inner-back", close: "inner-close")
        XCTAssertEqual(named.back, "inner-back")
        XCTAssertEqual(named.close, "inner-close")

        let closeOnly = BottomSheet<EmptyView>.headerIdentifiers(back: nil, close: "inner-close")
        XCTAssertEqual(closeOnly.back, "navigationbar-back")
        XCTAssertEqual(closeOnly.close, "inner-close")

        let unnamed = BottomSheet<EmptyView>.headerIdentifiers(back: nil, close: nil)
        XCTAssertEqual(unnamed.back, "navigationbar-back")
        XCTAssertEqual(unnamed.close, "navigationbar-close")
    }
}
