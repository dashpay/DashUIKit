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

/// `AddressFieldView`'s text view in a key window: focus, caret, undo and what VoiceOver reads.
@MainActor
final class AddressFieldTextViewHostedTests: XCTestCase {

    private final class Model: ObservableObject {
        @Published var text = ""
        @Published var isDisabled = false
        @Published var isFocused = false
    }

    private struct Host: View {
        @ObservedObject var model: Model

        var body: some View {
            AddressFieldView(
                text: $model.text,
                label: "Username",
                placeholder: "Enter a username",
                hasError: false,
                isDisabled: model.isDisabled,
                isFocused: $model.isFocused)
            .padding()
        }
    }

    private var window: UIWindow?

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
        try await super.tearDown()
    }

    private func host<Content: View>(_ view: Content) -> UIHostingController<Content> {
        let controller = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 600))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        self.window = window
        return controller
    }

    /// Waits up to five seconds for `condition`, then lets pending updates land.
    private func wait(until condition: () -> Bool = { true }) async throws {
        for _ in 0..<100 where !condition() {
            try await Task.sleep(for: .milliseconds(50))
        }
        try await Task.sleep(for: .milliseconds(300))
    }

    private func textView(in view: UIView) -> UITextView? {
        if let textView = view as? UITextView { return textView }
        return view.subviews.lazy.compactMap { self.textView(in: $0) }.first
    }

    private func hostedField(_ model: Model) async throws -> UITextView {
        let controller = host(Host(model: model))
        try await wait { self.textView(in: controller.view) != nil }
        return try XCTUnwrap(textView(in: controller.view))
    }

    func testDisablingAFocusedFieldDropsFocusAndEnablingItLeavesTheKeyboardDown() async throws {
        let model = Model()
        let field = try await hostedField(model)
        model.isFocused = true
        try await wait { field.isFirstResponder }
        XCTAssertTrue(field.isFirstResponder)

        model.isDisabled = true
        try await wait { !model.isFocused }
        XCTAssertFalse(field.isFirstResponder)
        XCTAssertFalse(model.isFocused, "the host still sees the field focused")

        model.isDisabled = false
        try await wait()
        XCTAssertFalse(field.isFirstResponder, "the keyboard came back without a tap")
        XCTAssertFalse(model.isFocused)
    }

    func testAColourChangeKeepsTheCaret() async throws {
        let model = Model()
        model.text = "abZcdef"
        let field = try await hostedField(model)
        model.isFocused = true
        try await wait { field.isFirstResponder }
        field.selectedRange = NSRange(location: 3, length: 0)

        window?.overrideUserInterfaceStyle = .dark
        try await wait()
        XCTAssertEqual(field.selectedRange, NSRange(location: 3, length: 0))
    }

    func testVoiceOverReadsThePlaceholderWhileEmptyAndTheDisabledState() async throws {
        let model = Model()
        let field = try await hostedField(model)
        XCTAssertEqual(field.accessibilityHint, "Enter a username")
        XCTAssertFalse(field.accessibilityTraits.contains(.notEnabled))

        model.text = "alice"
        try await wait()
        XCTAssertNil(field.accessibilityHint)

        model.isDisabled = true
        try await wait()
        XCTAssertTrue(field.accessibilityTraits.contains(.notEnabled))

        model.isDisabled = false
        try await wait()
        XCTAssertFalse(field.accessibilityTraits.contains(.notEnabled))
    }

    func testAPasteWithALineBreakCanBeUndone() async throws {
        let model = Model()
        model.text = "ab"
        let field = try await hostedField(model)
        model.isFocused = true
        try await wait { field.isFirstResponder }
        field.selectedRange = NSRange(location: 2, length: 0)

        let delegate = try XCTUnwrap(field.delegate as? AddressFieldTextView.Coordinator)
        XCTAssertFalse(delegate.textView(field, shouldChangeTextIn: field.selectedRange, replacementText: "c\nd"))
        XCTAssertEqual(field.text, "abcd")
        XCTAssertEqual(model.text, "abcd")
        XCTAssertEqual(field.selectedRange, NSRange(location: 4, length: 0))

        let undoManager = try XCTUnwrap(field.undoManager)
        undoManager.endUndoGrouping()
        undoManager.beginUndoGrouping()
        XCTAssertTrue(undoManager.canUndo, "the paste left nothing to undo")
    }

    func testWithNoWidthProposedTheTextTakesItsOwnWidth() async throws {
        let field = AddressFieldTextView(
            text: .constant("alice"),
            isFocused: .constant(false),
            textColor: .black,
            tintColor: .black,
            isEditable: true,
            placeholder: "",
            accessibilityLabel: "Username",
            accessibilityIdentifier: nil,
            onReturn: nil)
        let controller = host(field.fixedSize())
        try await wait()
        let size = controller.sizeThatFits(in: CGSize(width: 390, height: 600))
        XCTAssertLessThan(size.width, 200)
        XCTAssertGreaterThan(size.width, 0)
    }
}
#endif
