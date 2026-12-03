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

// MARK: - BackgroundBlurView

struct BackgroundBlurView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - ToastStyle

public enum ToastStyle {
    case warning, info, error, success, copied, loading, noInternet

    /// The leading icon; `nil` for `loading`, which draws `LoadingSpinner`.
    var icon: DashIcon.Toast? {
        switch self {
        case .warning: return .warning
        case .info:    return .info
        case .error:   return .error
        case .success: return .success
        case .copied:  return .copied
        case .loading: return nil
        case .noInternet: return .noWifi
        }
    }
}

// MARK: - Toast

/// UI tests find the dismiss button by its accessibility identifier, `toast-close`.
public struct Toast: View {

    private let style: ToastStyle
    private let message: String
    let accessibilityLabel: Text
    let dismissAccessibilityLabel: Text
    private let onDismiss: (() -> Void)?

    /// With `onDismiss` the toast has a dismiss button that reads "Close", in English: the
    /// package ships no translations. `dismissAccessibilityLabel:` names it.
    public init(
        style: ToastStyle,
        message: String,
        onDismiss: (() -> Void)? = nil
    ) {
        self.init(style: style, message: message, accessibilityLabel: Text(message), onDismiss: onDismiss)
    }

    /// `accessibilityLabel` is what VoiceOver reads instead of `message`, for a
    /// host that wants the style spoken too ("Error, payment failed"). It is a
    /// `Text`, so the host localizes it as it would a `Button` title. It replaces
    /// the message's label, so pass a new one with every new message. The icon
    /// itself is never read.
    public init(
        style: ToastStyle,
        message: String,
        accessibilityLabel: Text,
        onDismiss: (() -> Void)? = nil
    ) {
        self.init(style: style, message: message, accessibilityLabel: accessibilityLabel, dismissAccessibilityLabel: nil, onDismiss: onDismiss)
    }

    /// `dismissAccessibilityLabel` is what VoiceOver reads for the dismiss button; `nil` keeps
    /// the default "Close". Name the button when another control next to the toast
    /// reads "Close" too, such as the header button of a `BottomSheet`, or when the host
    /// is localized: the package ships no translations. Without `onDismiss` there is no
    /// button, and the label is not used. Without an `accessibilityLabel` VoiceOver
    /// reads `message`.
    public init(
        style: ToastStyle,
        message: String,
        accessibilityLabel: Text? = nil,
        dismissAccessibilityLabel: Text?,
        onDismiss: (() -> Void)? = nil
    ) {
        self.style = style
        self.message = message
        self.accessibilityLabel = accessibilityLabel ?? Text(message)
        self.dismissAccessibilityLabel = dismissAccessibilityLabel ?? Text(NSLocalizedString("Close", bundle: .module, comment: "DashUIKit"))
        self.onDismiss = onDismiss
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 8) {
            HStack(alignment: .top, spacing: 0) {
                // Otherwise VoiceOver reads the asset name ("toast-warning, image").
                leadingIcon
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)

                Text(message)
                    .dashFont(.footnoteMedium)
                    .foregroundStyle(Color.dash.toastText)
                    .padding(.vertical, 3)
                    .padding(.leading, 8)
                    .accessibilityLabel(accessibilityLabel)
            }
            .padding(.trailing, 8)

            if let onDismiss {
                Spacer(minLength: 10)

                Button(action: onDismiss) {
                    XmarkIcon(color: Color.dash.toastText)
                        .padding(8)
                        .background(Circle().fill(Color.dash.whiteAlpha10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(dismissAccessibilityLabel)
                .accessibilityIdentifier(ControlIdentifier.toastClose.rawValue)
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .background(
            ZStack {
                BackgroundBlurView()
                Color.dash.toastBackground
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var leadingIcon: some View {
        if let icon = style.icon {
            icon.image
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
        } else {
            // Reuse the design-system spinner (12 spokes at graduated opacity).
            // LoadingSpinner applies its own per-spoke opacity on top of toastText.
            LoadingSpinner(size: 16, color: Color.dash.toastText)
        }
    }
}

// MARK: - Preview

#if DEBUG

#Preview {
    VStack(spacing: 12) {
        Toast(style: .warning, message: "Some coins are not available", onDismiss: {})
        Toast(style: .info, message: "Heads up", onDismiss: {})
        Toast(style: .error, message: "Something went wrong", onDismiss: {})
        Toast(style: .error, message: "Payment failed", accessibilityLabel: Text("Error, payment failed"), onDismiss: {})
        Toast(style: .info, message: "Another request arrived", dismissAccessibilityLabel: Text("Dismiss notice"), onDismiss: {})
        Toast(style: .success, message: "Done", onDismiss: {})
        Toast(style: .copied, message: "Copied to clipboard")
        Toast(style: .loading, message: "Loading…")
        Toast(style: .noInternet, message: "No internet connection")
    }
    .padding()
    .background(Color.dash.blue)
}

#endif
#endif // canImport(UIKit)
