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

/// A glyph that points along the reading direction is the mirror image of itself
/// in a right-to-left layout.
@MainActor
final class RightToLeftMirroringTests: XCTestCase {

    func testTheBackIconMirrors() throws {
        // Cropped inside the circle, so that its border does not count as ink.
        try assertMirrors(glyph(of: NavigationBarElement.back.icon), points: .left)
        try assertMirrors(glyph(of: NavigationBarCircleIcon(DashIcon.NavigationBar.back.source)), points: .left)
    }

    func testTheIconsThatPointAlongTheLineMirror() throws {
        try assertMirrors(DashIcon.Features.selectedList.image, heavier: .right)
        try assertMirrors(DashIcon.Menu.logout.image, heavier: .left)
    }

    /// The swap badge turns its icon clockwise in both directions: right-to-left would negate the
    /// rotation, so a tap would spin it the other way.
    func testTheSwapBadgeTurnsClockwiseInBothDirections() throws {
        let badge = ConverterArrowBadge(onSwap: {})
        // A positive angle turns clockwise in a left-to-right layout.
        let clockwise = try render(DashIcon.Common.diagonalUpDown.image.rotationEffect(.degrees(45)), .leftToRight)
        let counterClockwise = try render(DashIcon.Common.diagonalUpDown.image.rotationEffect(.degrees(-45)), .leftToRight)
        XCTAssertFalse(clockwise.darkness == counterClockwise.darkness, "The icon looks the same turned either way")
        for direction in [LayoutDirection.leftToRight, .rightToLeft] {
            let turned = try render(badge.turnedIcon(.diagonalUpDown, by: 45), direction)
            XCTAssertGreaterThan(Set(turned.darkness).count, 1, "Nothing was drawn: \(direction)")
            // Not `XCTAssertEqual`, which would print every pixel.
            XCTAssertTrue(turned.darkness == clockwise.darkness, "Not turned clockwise: \(direction)")
        }
    }

    func testTheConverterCardDisclosureChevronMirrors() throws {
        let card = ConverterCard(
            fromItem: ConverterCardItem(icon: nil, title: "A", onTap: {}),
            toItem: ConverterCardItem(icon: nil, title: "B", onTap: {}))
            .frame(width: 320)
        // 24pt: the padding and the chevron, without the text, which never mirrors.
        try assertMirrors(card, trailingWidth: 48, points: .right)
    }

    /// Every other bundled icon is drawn the same in both directions.
    func testTheOtherBundledIconsDoNotMirror() throws {
        let mirrored: Set<String> = [
            DashIcon.NavigationBar.back.assetName,
            DashIcon.Features.selectedList.assetName,
            DashIcon.Menu.logout.assetName,
        ]
        for name in DashIconGroups.all.joined().map(\.assetName) where !mirrored.contains(name) {
            let icon = Image(dash: .custom(name, bundle: .dashUIKit))
            // Every variant has its own files. Over gray, so that white and black artwork both show.
            for (scheme, scale) in [(ColorScheme.light, 2), (.light, 3), (.dark, 2), (.dark, 3)] {
                let ltr = try render(icon, .leftToRight, scheme: scheme, scale: CGFloat(scale), over: .gray)
                let rtl = try render(icon, .rightToLeft, scheme: scheme, scale: CGFloat(scale), over: .gray)
                XCTAssertGreaterThan(Set(ltr.darkness).count, 1, "Nothing was drawn: \(name), \(scheme)")
                // Not `XCTAssertEqual`, which would print every pixel.
                XCTAssertTrue(ltr.darkness == rtl.darkness, "Mirrored: \(name), \(scheme), \(scale)x")
            }
        }
    }

    // MARK: - Rendering

    private func glyph(of icon: some View) -> some View {
        icon.frame(width: 14, height: 14).clipped()
    }

    private func assertMirrors(
        _ view: some View, trailingWidth: Int? = nil,
        points: Side? = nil, heavier: Side? = nil, file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let ltr = try render(view, .leftToRight)
        let rtl = try render(view, .rightToLeft)
        XCTAssertEqual(ltr.width, rtl.width, file: file, line: line)
        XCTAssertEqual(ltr.height, rtl.height, file: file, line: line)
        let columns = trailingWidth ?? ltr.width
        var ink = 0, differing = 0
        for y in 0..<ltr.height {
            for x in (ltr.width - columns)..<ltr.width {
                let drawn = ltr[x, y]
                ink += drawn > 32 ? 1 : 0
                differing += abs(drawn - rtl[ltr.width - 1 - x, y]) > 32 ? 1 : 0
            }
        }
        XCTAssertGreaterThan(ink, 0, "Nothing was drawn", file: file, line: line)
        XCTAssertEqual(differing, 0, "Pixels that are not mirrored", file: file, line: line)

        // Mirroring alone would also hold for an icon drawn the wrong way round in both directions.
        // The first glyph, when there are several below one another.
        let rows = (0..<ltr.height)
            .map { inkCenter(of: ltr, row: $0, columns: (ltr.width - columns)..<ltr.width) }
            .drop { $0 == nil }
            .prefix { $0 != nil }
            .compactMap { $0 }
        if let points, let top = rows.first, let bottom = rows.last {
            let tip = rows[rows.count / 2], ends = (top + bottom) / 2
            XCTAssertEqual(tip < ends ? Side.left : .right, points, "Points the wrong way", file: file, line: line)
        }
        if let heavier {
            let half = ltr.width / 2
            let left = shade(of: ltr, columns: 0..<half)
            let right = shade(of: ltr, columns: (ltr.width - half)..<ltr.width)
            XCTAssertEqual(left > right ? Side.left : .right, heavier, "Drawn the wrong way", file: file, line: line)
        }
    }

    private enum Side { case left, right }

    /// The middle of the drawn pixels of a row, or `nil` if it has none.
    private func inkCenter(of pixels: Pixels, row: Int, columns: Range<Int>) -> Double? {
        let drawn = columns.filter { pixels[$0, row] > 32 }
        return drawn.isEmpty ? nil : Double(drawn.reduce(0, +)) / Double(drawn.count)
    }

    private func shade(of pixels: Pixels, columns: Range<Int>) -> Int {
        (0..<pixels.height).reduce(0) { sum, y in columns.reduce(sum) { $0 + pixels[$1, y] } }
    }

    private struct Pixels {
        let width: Int, height: Int
        let darkness: [UInt8]
        subscript(x: Int, y: Int) -> Int { Int(darkness[y * width + x]) }
    }

    /// The darkness of each pixel, over white at 2x by default: the 7pt glyph in the 34pt
    /// circle starts at 13.5pt, between two pixels at 1x.
    private func render(
        _ view: some View, _ direction: LayoutDirection,
        scheme: ColorScheme = .light, scale: CGFloat = 2, over background: Color = .white
    ) throws -> Pixels {
        let renderer = ImageRenderer(content: view
            .background(background)
            .environment(\.layoutDirection, direction)
            .environment(\.colorScheme, scheme))
        renderer.scale = scale
        let image = try XCTUnwrap(renderer.cgImage)
        var gray = [UInt8](repeating: 255, count: image.width * image.height)
        try gray.withUnsafeMutableBytes { buffer in
            let context = try XCTUnwrap(CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return Pixels(width: image.width, height: image.height, darkness: gray.map { 255 - $0 })
    }
}
#endif
