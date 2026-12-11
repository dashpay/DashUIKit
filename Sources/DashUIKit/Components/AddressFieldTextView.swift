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
/// keyboard and runs `onReturn`. A pasted line break is left out of the pasted text. While it
/// cannot be edited it holds no focus.
struct AddressFieldTextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var isFocused: Bool
    let textColor: Color
    let tintColor: Color
    let isEditable: Bool
    let placeholder: String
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
        } else if view.markedTextRange == nil, let current = view.attributedText, current.length > 0 {
            // A new colour (dark mode, disabled) restyles the same text; the caret stays where it was.
            let restyled = NSMutableAttributedString(attributedString: current)
            restyled.setAttributes(attributes, range: NSRange(location: 0, length: restyled.length))
            if !restyled.isEqual(to: current) {
                let selection = view.selectedRange
                view.attributedText = restyled
                view.selectedRange = selection
            }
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
        // The placeholder is a SwiftUI `Text` hidden from VoiceOver, so it is read from here.
        view.accessibilityHint = text.isEmpty && !placeholder.isEmpty ? placeholder : nil
        if isEditable {
            view.accessibilityTraits.remove(.notEnabled)
        } else {
            view.accessibilityTraits.insert(.notEnabled)
        }

        // Focus follows the host's flag; the change of first responder is left to the next turn of
        // the run loop, as SwiftUI does not expect it while it updates the view. A field that cannot
        // be edited gives its focus back, so enabling it again does not raise the keyboard.
        let coordinator = context.coordinator
        if isFocused, isEditable, !view.isFirstResponder {
            DispatchQueue.main.async { if self.isFocused, view.window != nil { view.becomeFirstResponder() } }
        } else if !isFocused, view.isFirstResponder {
            DispatchQueue.main.async { if !self.isFocused { view.resignFirstResponder() } }
        } else if isFocused, !isEditable {
            DispatchQueue.main.async {
                guard !coordinator.parent.isEditable else { return }
                view.resignFirstResponder()
                if coordinator.parent.isFocused { coordinator.parent.isFocused = false }
            }
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        // With no width proposed (an ideal size) the text takes its own width, on one line.
        let fitting = uiView.sizeThatFits(
            CGSize(width: proposal.width ?? .greatestFiniteMagnitude, height: .greatestFiniteMagnitude))
        let width = proposal.width ?? ceil(fitting.width)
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
            if replacementText == "\n" {
                // Return: the text and its selection stay as they are.
                parent.isFocused = false
                textView.resignFirstResponder()
                parent.onReturn?()
                return false
            }
            // A paste or dictation that holds a line break: the text without it, and no submit.
            // Nothing but line breaks changes nothing, so a selection is not replaced by nothing.
            let pasted = replacementText.filter { !$0.isNewline }
            guard !pasted.isEmpty,
                  let start = textView.position(from: textView.beginningOfDocument, offset: range.location),
                  let end = textView.position(from: start, offset: range.length),
                  let target = textView.textRange(from: start, to: end) else { return false }
            // Through the text input path, so the edit can be undone and the delegate hears of it.
            textView.replace(target, withText: pasted)
            if parent.text != textView.text { parent.text = textView.text }
            return false
        }

        func textViewDidChange(_ textView: UITextView) {
            if parent.text != textView.text { parent.text = textView.text }
        }

        func textViewDidBeginEditing(_ textView: UITextView) {
            if !parent.isFocused { parent.isFocused = true }
        }

        func textViewDidEndEditing(_ textView: UITextView) {
            // Disabling the field ends editing while SwiftUI updates the view: the flag is set on the
            // next turn of the run loop, unless the field has the focus again by then.
            DispatchQueue.main.async {
                if self.parent.isFocused, !textView.isFirstResponder { self.parent.isFocused = false }
            }
        }
    }
}
#endif
