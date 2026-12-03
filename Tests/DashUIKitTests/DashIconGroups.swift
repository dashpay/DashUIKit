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

import Foundation
import XCTest
@testable import DashUIKit

/// Every icon group of `Foundation/Icon_DashUI.swift`, for the tests that go over all bundled
/// icons. `DashIconGroupsTests` fails when a group is declared there and not listed here.
enum DashIconGroups {
    static var all: [[any DashIconAsset]] {
        [
            DashIcon.Common.allCases, DashIcon.Icons.allCases, DashIcon.Illustrations.allCases,
            DashIcon.Features.allCases, DashIcon.Checkbox.allCases, DashIcon.SegmentedControl.allCases,
            DashIcon.SearchBar.allCases, DashIcon.Menu.allCases, DashIcon.NavigationBar.allCases,
            DashIcon.SystemMessage.allCases, DashIcon.Toast.allCases, DashIcon.Voting.allCases,
            DashIcon.Other.allCases, DashIcon.AdditionalInfo.allCases, DashIcon.Transaction.allCases,
        ]
    }
}

final class DashIconGroupsTests: XCTestCase {

    func testEveryDeclaredGroupIsListed() throws {
        let source = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/DashUIKit/Foundation/Icon_DashUI.swift")
        let text = try String(contentsOf: source, encoding: .utf8)
        let declared = try NSRegularExpression(pattern: #"enum \w+: String, CaseIterable, DashIconAsset"#)
            .numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text))
        XCTAssertGreaterThan(declared, 0, "No group found in \(source.path)")
        XCTAssertEqual(DashIconGroups.all.count, declared)
    }
}
