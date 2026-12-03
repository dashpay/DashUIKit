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

/// A search field whose cancel button slides in while it has focus. UI tests find the field,
/// the clear button and Cancel by their accessibility identifiers: `searchbar-field`,
/// `searchbar-clear` and `searchbar-cancel`.
public struct SearchBar: View {
    private enum Layout {
        static let fieldHeight: CGFloat = 40
        static let fieldCornerRadius: CGFloat = 14
        static let fieldHorizontalPadding: CGFloat = 14
        static let fieldSpacing: CGFloat = 10
        static let cancelHorizontalPadding: CGFloat = 12
        static let cancelVerticalPadding: CGFloat = 6
        static let animationDuration: TimeInterval = 0.25
    }

    @Binding private var text: String
    private let placeholder: String

    @FocusState private var isFocused: Bool

    public init(
        text: Binding<String>,
        placeholder: String? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
            ?? NSLocalizedString("Search", bundle: .module, comment: "DashUIKit")
    }

    public var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: Layout.fieldSpacing) {
                magnifyingGlass
                searchField
                clearButton
            }
            .padding(.horizontal, Layout.fieldHorizontalPadding)
            .frame(height: Layout.fieldHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.dash.searchBackground)
            .clipShape(RoundedRectangle(cornerRadius: Layout.fieldCornerRadius, style: .continuous))

            if isFocused {
                cancelButton
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: Layout.animationDuration), value: isFocused)
    }

    private var magnifyingGlass: some View {
        DashIcon.SearchBar.magnifyingglassIcon.image
            .resizable()
            .scaledToFit()
            .frame(maxHeight: 15)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var clearButton: some View {
        if !text.isEmpty {
            Button(
                action: { text = "" },
                label: {
                    DashIcon.SearchBar.xmarkIcon.image
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 15)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
            )
            .accessibilityLabel(Text(NSLocalizedString("Clear", bundle: .module, comment: "DashUIKit")))
            .accessibilityIdentifier(ControlIdentifier.searchBarClear.rawValue)
        }
    }

    private var cancelButton: some View {
        Button(
            action: {
                text = ""
                isFocused = false
            },
            label: {
                Text(NSLocalizedString("Cancel", bundle: .module, comment: "DashUIKit"))
                    .font(Font.dash.footnote.weight(.semibold))
                    .padding(.horizontal, Layout.cancelHorizontalPadding)
                    .padding(.vertical, Layout.cancelVerticalPadding)
            }
        )
        .tint(Color.dash.primaryText)
        .accessibilityIdentifier(ControlIdentifier.searchBarCancel.rawValue)
    }

    private var searchField: some View {
        TextField(
            text: $text,
            // A prompt must stay a `Text`; `dashFont` returns `some View`, and a
            // line height cannot be applied to `Text` anyway.
            prompt: Text(placeholder)
                .font(Font.dash.subhead)
                .foregroundStyle(Color.dash.searchPlaceholder)
        ) {
            EmptyView()
        }
        .dashFont(.subhead)
        .foregroundStyle(Color.dash.primaryText)
        .tint(Color.dash.primaryText)
        .focused($isFocused)
        .accessibilityIdentifier(ControlIdentifier.searchBarField.rawValue)
    }
}

// MARK: - Preview

#if DEBUG

#Preview("Empty") {
    @Previewable @State var text = ""
    SearchBar(text: $text)
        .padding()
}

#Preview("Empty, dark") {
    @Previewable @State var text = ""
    SearchBar(text: $text)
        .padding()
        .background(Color.dash.primaryBackground)
        .preferredColorScheme(.dark)
}

#Preview("Typed") {
    @Previewable @State var text = "Dash"
    SearchBar(text: $text)
        .padding()
}

#Preview("Typed, dark") {
    @Previewable @State var text = "Dash"
    SearchBar(text: $text)
        .padding()
        .background(Color.dash.primaryBackground)
        .preferredColorScheme(.dark)
}

#endif // DEBUG
#endif // canImport(UIKit)
