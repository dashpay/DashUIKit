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
final class SystemMessageViewAccessibilityTests: XCTestCase {

    private let close = Text(NSLocalizedString("Close", bundle: .dashUIKit, comment: "DashUIKit"))

    func testTheCloseButtonReadsCloseUnlessTheHostNamesIt() {
        XCTAssertEqual(SystemMessageView(title: "Address expired", onClose: {}).closeAccessibilityLabel, close)
        XCTAssertEqual(SystemMessageView(title: "Address expired", closeAccessibilityLabel: nil, onClose: {}).closeAccessibilityLabel, close)
    }

    func testTheHostNamesTheCloseButton() {
        let message = SystemMessageView(title: "Address expired", closeAccessibilityLabel: Text("Dismiss address notice"), onClose: {})

        XCTAssertEqual(message.closeAccessibilityLabel, Text("Dismiss address notice"))
    }

    func testBothInitializersStoreTheSameContent() {
        var ran: [String] = []
        let plain = SystemMessageView(
            title: "Address expired", subtitle: "Generate a new one.", icon: .system("clock"), backgroundColor: .red,
            buttonName: "Renew", onAction: { ran.append("renew") },
            secondaryButtonName: "Extend", onSecondaryAction: { ran.append("extend") },
            onClose: { ran.append("close") }, buttonStyle: .plainBlue)
        let labelled = SystemMessageView(
            title: "Address expired", subtitle: "Generate a new one.", icon: .system("clock"), backgroundColor: .red,
            buttonName: "Renew", onAction: { ran.append("renew") },
            secondaryButtonName: "Extend", onSecondaryAction: { ran.append("extend") },
            closeAccessibilityLabel: Text("Dismiss"), onClose: { ran.append("close") }, buttonStyle: .plainBlue)

        for message in [plain, labelled] {
            XCTAssertEqual(message.title, "Address expired")
            XCTAssertEqual(message.subtitle, "Generate a new one.")
            XCTAssertEqual(message.backgroundColor, .red)
            XCTAssertEqual(message.buttonName, "Renew")
            XCTAssertEqual(message.secondaryButtonName, "Extend")
            XCTAssertEqual(String(describing: message.icon), String(describing: DashIconSource.system("clock")))
            XCTAssertEqual(String(describing: message.buttonStyle), String(describing: DashButtonStyle.plainBlue))

            ran = []
            message.onAction?()
            message.onSecondaryAction?()
            message.onClose?()
            XCTAssertEqual(ran, ["renew", "extend", "close"])
        }
    }

    func testBothInitializersHaveTheSameDefaults() {
        let plain = SystemMessageView(title: "Address expired")
        let labelled = SystemMessageView(title: "Address expired", closeAccessibilityLabel: nil)

        for message in [plain, labelled] {
            XCTAssertNil(message.subtitle)
            XCTAssertNil(message.buttonName)
            XCTAssertNil(message.onAction)
            XCTAssertNil(message.secondaryButtonName)
            XCTAssertNil(message.onSecondaryAction)
            XCTAssertNil(message.onClose)
        }
        XCTAssertEqual(String(describing: labelled.icon), String(describing: plain.icon))
        XCTAssertEqual(labelled.backgroundColor, plain.backgroundColor)
        XCTAssertEqual(String(describing: labelled.buttonStyle), String(describing: plain.buttonStyle))
    }
}
#endif
