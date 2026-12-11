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

#if canImport(UIKit)
import SwiftUI
import UIKit
import XCTest
@testable import DashUIKit

/// The text of `AddressFieldView` never takes a line break: Return submits, a paste loses it.
@MainActor
final class AddressFieldTextViewTests: XCTestCase {

    private var text = ""
    private var isFocused = true
    private var returns = 0

    private func coordinator() -> AddressFieldTextView.Coordinator {
        let field = AddressFieldTextView(
            text: Binding(get: { self.text }, set: { self.text = $0 }),
            isFocused: Binding(get: { self.isFocused }, set: { self.isFocused = $0 }),
            textColor: .black,
            tintColor: .black,
            isEditable: true,
            placeholder: "",
            accessibilityLabel: "Username",
            accessibilityIdentifier: nil,
            onReturn: { self.returns += 1 })
        return AddressFieldTextView.Coordinator(field)
    }

    private func textView(_ string: String, selected: NSRange) -> UITextView {
        let view = UITextView()
        view.text = string
        view.selectedRange = selected
        return view
    }

    func testReturnSubmitsAndLeavesTheTextAndItsSelection() {
        text = "alice"
        let view = textView("alice", selected: NSRange(location: 0, length: 5))
        let typed = coordinator().textView(view, shouldChangeTextIn: NSRange(location: 0, length: 5), replacementText: "\n")
        XCTAssertFalse(typed)
        XCTAssertEqual(view.text, "alice")
        XCTAssertEqual(text, "alice")
        XCTAssertEqual(returns, 1)
        XCTAssertFalse(isFocused)
    }

    func testAPastedLineBreakIsLeftOutWithoutSubmitting() {
        text = "ab"
        let view = textView("ab", selected: NSRange(location: 2, length: 0))
        let typed = coordinator().textView(view, shouldChangeTextIn: NSRange(location: 2, length: 0), replacementText: "c\nd\r\n")
        XCTAssertFalse(typed)
        XCTAssertEqual(view.text, "abcd")
        XCTAssertEqual(text, "abcd")
        XCTAssertEqual(view.selectedRange, NSRange(location: 4, length: 0))
        XCTAssertEqual(returns, 0)
        XCTAssertTrue(isFocused)
    }

    func testOnlyAPlainLineBreakIsReturn() {
        for input in ["\n\n", "\r\n", "\r", "\u{2028}"] {
            text = "alice"
            isFocused = true
            let view = textView("alice", selected: NSRange(location: 1, length: 3))
            let typed = coordinator().textView(view, shouldChangeTextIn: NSRange(location: 1, length: 3), replacementText: input)
            XCTAssertFalse(typed, input.debugDescription)
            XCTAssertEqual(view.text, "alice", input.debugDescription)
            XCTAssertEqual(text, "alice", input.debugDescription)
            XCTAssertEqual(view.selectedRange, NSRange(location: 1, length: 3), input.debugDescription)
            XCTAssertEqual(returns, 0, input.debugDescription)
            XCTAssertTrue(isFocused, input.debugDescription)
        }
    }

    /// One and two lines as TextKit lays them out, with the field's attributes.
    private func laidOutHeight(_ string: String, width: CGFloat) -> CGFloat {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = AddressFieldTextView.lineSpacing
        let view = UITextView(usingTextLayoutManager: false)
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.isScrollEnabled = false
        view.attributedText = NSAttributedString(
            string: string, attributes: [.font: AddressFieldTextView.font, .paragraphStyle: paragraph])
        return view.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)).height
    }

    func testTheFieldIsTallEnoughForBothLines() {
        let address = "bc1qxy2kgdygjrsqtzq2n0yrf2493p83kkfjhx0wlh"
        XCTAssertEqual(AddressFieldTextView.height(lines: 1), laidOutHeight(address, width: .greatestFiniteMagnitude))
        XCTAssertEqual(AddressFieldTextView.height(lines: 2), laidOutHeight(address, width: 250))
    }

    func testOtherTextIsTypedAsIs() {
        let view = textView("ab", selected: NSRange(location: 2, length: 0))
        XCTAssertTrue(coordinator().textView(view, shouldChangeTextIn: NSRange(location: 2, length: 0), replacementText: "c"))
        XCTAssertEqual(returns, 0)
    }
}
#endif
