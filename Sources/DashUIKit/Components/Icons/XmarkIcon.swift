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

// MARK: - XmarkIcon

/// A code-drawn "✕" (close) icon. Mirrors the source SVG (9×9 viewBox, two diagonals
/// inset from 0.75 to 7.75, round caps/joins). Scales cleanly to any `size`.
public struct XmarkIcon: View {
    public var size: CGFloat = 9
    public var color: Color = Color.dash.primaryText
    public var lineWidth: CGFloat = 1.5

    /// A public struct gets no public memberwise initializer, so this one is
    /// written out to keep the call site unchanged for module-internal users
    /// and available to app code.
    public init(
        size: CGFloat = 9,
        color: Color = Color.dash.primaryText,
        lineWidth: CGFloat = 1.5
    ) {
        self.size = size
        self.color = color
        self.lineWidth = lineWidth
    }

    public var body: some View {
        XmarkShape()
            .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

// MARK: - XmarkShape

/// Two diagonal strokes forming an "✕". Endpoints are normalized from the 9-unit
/// source viewBox (inset 0.75 → 7.75) so the cross keeps its proportions at any size.
private struct XmarkShape: Shape {
    /// Each shape here declares how it behaves in a right-to-left layout: the default is not
    /// the same on every toolchain. The cross never mirrors: it
    /// is drawn off the centre of its box.
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    private let insetRatio: CGFloat = 0.75 / 9
    private let extentRatio: CGFloat = 7.75 / 9

    func path(in rect: CGRect) -> Path {
        let minX = rect.minX + rect.width * insetRatio
        let maxX = rect.minX + rect.width * extentRatio
        let minY = rect.minY + rect.height * insetRatio
        let maxY = rect.minY + rect.height * extentRatio

        var path = Path()
        path.move(to: CGPoint(x: minX, y: minY))
        path.addLine(to: CGPoint(x: maxX, y: maxY))
        path.move(to: CGPoint(x: minX, y: maxY))
        path.addLine(to: CGPoint(x: maxX, y: minY))
        return path
    }
}

#if DEBUG

#Preview {
    VStack(spacing: 24) {
        XmarkIcon()
        XmarkIcon(size: 24, color: .white, lineWidth: 2)
            .padding(20)
            .background(Circle().fill(Color.dash.blue))
        XmarkIcon(size: 40, color: .red, lineWidth: 3)
    }
    .padding()
}

#Preview("Right to left") {
    XmarkIcon(size: 40, color: Color.dash.red, lineWidth: 3)
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
}

#endif
