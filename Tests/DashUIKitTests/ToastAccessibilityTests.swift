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
final class ToastAccessibilityTests: XCTestCase {

    private let close = Text(NSLocalizedString("Close", bundle: .dashUIKit, comment: "DashUIKit"))

    func testTheDismissButtonReadsCloseUnlessTheHostNamesIt() {
        XCTAssertEqual(Toast(style: .info, message: "Heads up", onDismiss: {}).dismissAccessibilityLabel, close)
        XCTAssertEqual(Toast(style: .info, message: "Heads up", accessibilityLabel: Text("Info"), onDismiss: {}).dismissAccessibilityLabel, close)
        XCTAssertEqual(Toast(style: .info, message: "Heads up", dismissAccessibilityLabel: nil, onDismiss: {}).dismissAccessibilityLabel, close)
    }

    /// Every initializer passes the message's label on: the host's, or the message itself.
    func testEveryInitializerKeepsTheMessageLabel() {
        XCTAssertEqual(Toast(style: .info, message: "Heads up", onDismiss: {}).accessibilityLabel, Text(verbatim: "Heads up"))
        XCTAssertEqual(Toast(style: .info, message: "Heads up", accessibilityLabel: Text("Info, heads up"), onDismiss: {}).accessibilityLabel, Text("Info, heads up"))
        XCTAssertEqual(Toast(style: .info, message: "Heads up", dismissAccessibilityLabel: nil, onDismiss: {}).accessibilityLabel, Text(verbatim: "Heads up"))
    }

    func testTheHostNamesTheDismissButton() {
        let toast = Toast(style: .info, message: "Heads up", dismissAccessibilityLabel: Text("Dismiss notice"), onDismiss: {})

        XCTAssertEqual(toast.dismissAccessibilityLabel, Text("Dismiss notice"))
        XCTAssertEqual(toast.accessibilityLabel, Text(verbatim: "Heads up"))
    }

    func testTheDismissLabelDoesNotReplaceTheMessageLabel() {
        let toast = Toast(
            style: .error, message: "Payment failed", accessibilityLabel: Text("Error, payment failed"),
            dismissAccessibilityLabel: Text("Dismiss notice"), onDismiss: {})

        XCTAssertEqual(toast.dismissAccessibilityLabel, Text("Dismiss notice"))
        XCTAssertEqual(toast.accessibilityLabel, Text("Error, payment failed"))
    }
}
#endif
