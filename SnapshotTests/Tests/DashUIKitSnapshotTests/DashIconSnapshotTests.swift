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
import DashUIKit
import SwiftUI
import XCTest

@MainActor
final class DashIconSnapshotTests: XCTestCase {

    /// The menu and list icons that follow the reading direction, mirrored.
    func testRightToLeft() throws {
        let view = HStack(spacing: 24) {
            DashIcon.Menu.logout.image
            DashIcon.Features.selectedList.image
            DashIcon.Menu.masternodeKeys.image
            DashIcon.Menu.file.image
            DashIcon.Menu.addressBook.image
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.layoutDirection, .rightToLeft)
        try assertComponentSnapshots(of: view, named: "right-to-left")
    }
}
#endif
