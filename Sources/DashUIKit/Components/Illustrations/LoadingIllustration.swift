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

import SwiftUI

// MARK: - LoadingIllustration

/// Wrapper that centers the loading spinner inside a fixed-size frame, matching the
/// Maya design (Figma node 6:254 — a 90×90 frame containing a 61.73 spinner).
public struct LoadingIllustration: View {

    /// Diameter of the spinner.
    public var size: CGFloat
    /// Spinner tint.
    public var color: Color
    /// Size of the surrounding square frame (the spinner is centered within it).
    public var containerSize: CGFloat

    public init(size: CGFloat = 61.73, color: Color = LoadingSpinner.defaultColor, containerSize: CGFloat = 90) {
        self.size = size
        self.color = color
        self.containerSize = containerSize
    }

    public var body: some View {
        ZStack {
            LoadingSpinner(size: size, color: color)
        }
        .frame(width: containerSize, height: containerSize)
    }
}

// MARK: - LoadingSpinner

/// A spinner built from `spokeCount` capsules arranged in a ring. Mirrors the standard iOS
/// `UIActivityIndicatorView`: the spokes are **static**, and instead of rotating the whole ring
/// the bright "head" steps clockwise from spoke to spoke while the others fade — i.e. each line
/// changes opacity in turn. The opacity crossfades between steps for a smooth iOS-style look.
public struct LoadingSpinner: View {

    /// Default tint — DS blue.
    public static let defaultColor = Color.dash.blue

    /// Diameter of the spinner.
    public let size: CGFloat
    /// Spoke tint.
    public let color: Color
    /// Number of spokes in the ring.
    public let spokeCount: Int
    /// Seconds for the bright head to travel once around the ring. A step lasts at least
    /// 1/60 s, so a ring of 12 spokes takes at least 0.2 s.
    public let duration: Double

    /// Index of the currently-brightest spoke; advances clockwise on each step.
    @State private var phase = 0
    /// Called after each step with the new `phase`. For tests. Stepping keeps the closure it
    /// started with until it restarts.
    var onStep: ((Int) -> Void)?

    public init(size: CGFloat = 61.73, color: Color = defaultColor, spokeCount: Int = 12, duration: Double = 1) {
        self.size = size
        self.color = color
        self.spokeCount = max(spokeCount, 1)
        self.duration = duration
    }

    private var stepInterval: Double { duration / Double(max(spokeCount, 1)) }

    public var body: some View {
        ZStack {
            ForEach(0..<spokeCount, id: \.self) { index in
                Capsule()
                    .fill(color)
                    .opacity(opacity(for: index))
                    // Proportions taken from the Figma SVG (viewBox 61.73):
                    // width 0.083·size, height 0.25·size, outer edge at radius 0.5·size.
                    .frame(width: size * 0.083, height: size * 0.25)
                    .offset(y: -size * 0.375)
                    .rotationEffect(.degrees(Double(index) / Double(spokeCount) * 360))
            }
        }
        .frame(width: size, height: size)
        // Right-to-left negates the spokes' rotation, and the head would step counter-clockwise.
        .environment(\.layoutDirection, .leftToRight)
        // A task, and not a publisher made in `init`: a parent that re-renders makes a new
        // struct, while the task belongs to the view, from its appearance to its disappearance.
        // NaN is unequal to itself, so it would restart the task on every render.
        .task(id: Cadence(stepInterval: stepInterval.isNaN ? .infinity : stepInterval, spokeCount: spokeCount)) {
            // `Duration` traps on a value that is not finite or too large: such a ring stands still.
            guard stepInterval.isFinite, stepInterval < 86_400 else { return }
            // A floor on the step, so that a short, zero or negative duration does not step
            // the main actor more than 60 times a second.
            let seconds = max(stepInterval, 1.0 / 60)
            let step = Duration.seconds(seconds)
            var next = ContinuousClock.now
            while true {
                // From the planned time, so that late wake-ups do not add up. Not in the past,
                // so that the missed steps are not made up for in a burst.
                next = max(next + step, .now)
                try? await Task.sleep(until: next, clock: .continuous)
                guard !Task.isCancelled else { return }
                // Step the bright head one spoke clockwise; crossfade the opacities.
                withAnimation(.linear(duration: seconds)) {
                    phase = (phase + 1) % spokeCount
                }
                onStep?(phase)
            }
        }
    }

    /// What the stepping depends on: a change restarts it.
    private struct Cadence: Equatable {
        let stepInterval: Double
        let spokeCount: Int
    }

    /// Graduated "comet-tail" opacity, brightest at the head (`phase`) and fading backward
    /// (counter-clockwise) along the ring, behind the head as it steps clockwise, like
    /// `UIActivityIndicatorView`.
    private func opacity(for index: Int) -> Double {
        guard spokeCount > 1 else { return 0.75 }
        // `phase` may still count the spokes of a larger ring until the next step.
        let distanceBehindHead = (phase % spokeCount - index + spokeCount) % spokeCount
        return 0.2 + 0.55 * (1 - Double(distanceBehindHead) / Double(spokeCount - 1))
    }
}

#if DEBUG

struct LoadingIllustration_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            LoadingIllustration()
            LoadingIllustration(size: 32, color: .red)
            LoadingSpinner(size: 24, color: .gray, spokeCount: 8, duration: 0.8)
            LoadingSpinner()
                .environment(\.layoutDirection, .rightToLeft)
        }
        .previewLayout(.sizeThatFits)
        .padding()
    }
}

#endif
