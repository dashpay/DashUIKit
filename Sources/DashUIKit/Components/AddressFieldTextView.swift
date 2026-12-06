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

/// The text of `AddressFieldView`: one value that wraps to at most two lines and never holds a
/// line break. SwiftUI's vertical `TextField` takes Return as a line break, after the text has
/// already changed; this view refuses it before it is typed, so a selection is kept, closes the
/// keyboard and runs `onReturn`. A pasted line break is left out of the pasted text.
struct AddressFieldTextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool
    let textColor: Color
    let tintColor: Color
    let isEditable: Bool
    let accessibilityLabel: String
    let accessibilityIdentifier: String?
    let onReturn: (() -> Void)?

    static let font = UIFont.systemFont(ofSize: DashTextStyle.subhead.size)
    static let maximumLines = 2
    /// One line as TextKit lays it out. It can be taller than `font.lineHeight` (a line rounded
    /// up to a whole point), and a view sized from the font alone has no room for its last line.
    @MainActor static let lineHeight: CGFloat = {
        let view = UITextView(usingTextLayoutManager: false)
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.isScrollEnabled = false
        view.attributedText = NSAttributedString(string: "0", attributes: [.font: font])
        let unbounded = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        return view.sizeThatFits(unbounded).height
    }()
    /// The room `dashLineHeight` adds to a line of `subhead` text: between two lines, and half of
    /// it above the first and below the last, as SwiftUI's `TextField` drew it.
    @MainActor static let lineSpacing = max(DashTextStyle.subhead.lineHeight - lineHeight, 0)
    @MainActor static let verticalPadding = lineSpacing / 2

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITextView {
        // TextKit 1: its layout honours `maximumNumberOfLines` when the view measures itself.
        let view = UITextView(usingTextLayoutManager: false)
        view.delegate = context.coordinator
        view.backgroundColor = .clear
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.textContainer.lineBreakMode = .byTruncatingTail
        view.autocapitalizationType = .none
        view.autocorrectionType = .no
        view.spellCheckingType = .no
        view.smartQuotesType = .no
        view.smartDashesType = .no
        view.smartInsertDeleteType = .no
        view.returnKeyType = .done
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return view
    }

    func updateUIView(_ view: UITextView, context: Context) {
        context.coordinator.parent = self
        let attributes = typingAttributes(in: context.environment)
        if view.text != text {
            view.attributedText = NSAttributedString(string: text, attributes: attributes)
        } else if let current = view.attributedText, current.length > 0 {
            let restyled = NSMutableAttributedString(attributedString: current)
            restyled.setAttributes(attributes, range: NSRange(location: 0, length: restyled.length))
            if !restyled.isEqual(to: current) { view.attributedText = restyled }
        }
        view.typingAttributes = attributes
        view.tintColor = UIColor(cgColor: tintColor.resolve(in: context.environment).cgColor)
        view.isEditable = isEditable
        // Unfocused, a value longer than two lines ends in an ellipsis; while it is typed, the field
        // stays two lines tall and scrolls, so the caret stays in sight.
        view.textContainer.maximumNumberOfLines = isFocused ? 0 : Self.maximumLines
        view.isScrollEnabled = isFocused
        view.isSelectable = isEditable
        view.accessibilityLabel = accessibilityLabel
        view.accessibilityIdentifier = accessibilityIdentifier

        // Focus follows the host's flag; the change of first responder is left to the next turn of
        // the run loop, as SwiftUI does not expect it while it updates the view.
        if isFocused, isEditable, !view.isFirstResponder {
            DispatchQueue.main.async { if self.isFocused, view.window != nil { view.becomeFirstResponder() } }
        } else if !isFocused, view.isFirstResponder {
            DispatchQueue.main.async { if !self.isFocused { view.resignFirstResponder() } }
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        let width = proposal.width ?? UIView.layoutFittingExpandedSize.width
        let fitting = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        let pitch = Self.lineHeight + Self.lineSpacing
        let lines = min(max(Int(((fitting.height + Self.lineSpacing) / pitch).rounded()), 1), Self.maximumLines)
        return CGSize(width: width, height: Self.height(lines: lines))
    }

    /// The height TextKit lays `lines` lines out in: `lineSpacing` sits between two lines, not after
    /// the last. A view any shorter leaves its last line out.
    @MainActor static func height(lines: Int) -> CGFloat {
        CGFloat(lines) * lineHeight + CGFloat(max(lines - 1, 0)) * lineSpacing
    }

    private func typingAttributes(in environment: EnvironmentValues) -> [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = Self.lineSpacing
        return [
            .font: Self.font,
            .paragraphStyle: paragraph,
            .foregroundColor: UIColor(cgColor: textColor.resolve(in: environment).cgColor)
        ]
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: AddressFieldTextView

        init(_ parent: AddressFieldTextView) { self.parent = parent }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText: String) -> Bool {
            guard replacementText.contains(where: \.isNewline) else { return true }
            if replacementText.allSatisfy(\.isNewline) {
                // Return: the text and its selection stay as they are.
                parent.isFocused = false
                textView.resignFirstResponder()
                parent.onReturn?()
                return false
            }
            // A paste that holds a line break: the text without it, and no submit.
            let pasted = replacementText.filter { !$0.isNewline }
            textView.textStorage.replaceCharacters(
                in: range, with: NSAttributedString(string: pasted, attributes: textView.typingAttributes))
            textView.selectedRange = NSRange(location: range.location + (pasted as NSString).length, length: 0)
            parent.text = textView.text
            return false
        }

        func textViewDidChange(_ textView: UITextView) {
            if parent.text != textView.text { parent.text = textView.text }
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            if !parent.isFocused { parent.isFocused = true }
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            if parent.isFocused { parent.isFocused = false }
        }
    }
}
#endif
