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

/// A mark with no reading direction is the same in both layout directions, and
/// a chevron is not.
@MainActor
final class RightToLeftIconTests: XCTestCase {

    /// `Layout.markBox` of `Criteria`, private there: the mark's box at the leading edge.
    private let criteriaMarkBox = 26

    func testTheCheckmarkIconIsTheSameInBothDirections() throws {
        try assertSame(CheckmarkIcon(size: 40, color: .black, lineWidth: 4), columns: 40)
    }

    func testTheMetMarkIsTheSameInBothDirections() throws {
        // The mark box, at the leading edge; the text does not count.
        try assertSame(Criteria([Criterion(text: "Rule", state: .met)]).frame(width: 200), columns: criteriaMarkBox)
    }

    func testTheCrossIsTheSameInBothDirections() throws {
        try assertSame(XmarkIcon(size: 40, color: .black, lineWidth: 4), columns: 40)
    }

    func testTheFailedMarkIsTheSameInBothDirections() throws {
        try assertSame(Criteria([Criterion(text: "Rule", state: .failed)]).frame(width: 200), columns: criteriaMarkBox)
    }

    func testTheInfoGlyphIsTheSameInBothDirections() throws {
        try assertSame(InfoRoundIcon(size: 44, color: .white, glyphColor: .black), columns: 44)
    }

    /// Drawn symmetric, so there is no asymmetry to look for.
    func testTheWarningMarkIsTheSameInBothDirections() throws {
        try assertSame(
            Criteria([Criterion(text: "Rule", state: .warning)]).frame(width: 200), columns: criteriaMarkBox, symmetric: true)
    }

    /// `.left` and `.right` swap; `.up` and `.down` keep pointing the same way.
    func testTheChevronIsMirrored() throws {
        for direction in [ChevronIcon.Direction.left, .right, .up, .down] {
            let chevron = ChevronIcon(direction: direction, size: 40, color: .black, lineWidth: 4)
            let ltr = try render(chevron, .leftToRight)
            let rtl = try render(chevron, .rightToLeft)
            guard ltr.width == rtl.width, ltr.height == rtl.height else {
                XCTFail("The sizes differ: \(direction)")
                continue
            }
            var drawn = 0, differing = 0
            for y in 0..<ltr.height {
                for x in 0..<ltr.width {
                    drawn += ltr[x, y] > 128 ? 1 : 0
                    differing += abs(ltr[x, y] - rtl[ltr.width - 1 - x, y]) > 32 ? 1 : 0
                }
            }
            XCTAssertGreaterThan(drawn, 0, "No chevron was drawn: \(direction)")
            XCTAssertEqual(differing, 0, "Pixels that are not the mirror image: \(direction)")
        }
    }

    /// Compares the leading `columns` points of `view` in the two directions.
    private func assertSame(
        _ view: some View, columns: Int, symmetric: Bool = false,
        file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let ltr = try render(view, .leftToRight)
        let rtl = try render(view, .rightToLeft)
        let crop = columns * 2
        guard ltr.width == rtl.width, ltr.height == rtl.height, crop <= ltr.width else {
            return XCTFail("The sizes differ, or \(columns)pt are not there", file: file, line: line)
        }
        var asymmetric = 0, differing = 0
        for y in 0..<ltr.height {
            for x in 0..<crop {
                let drawn = ltr[x, y]
                asymmetric += abs(drawn - ltr[crop - 1 - x, y]) > 32 ? 1 : 0
                differing += abs(drawn - rtl[rtl.width - crop + x, y]) > 32 ? 1 : 0
            }
        }
        // Without it a mark with no glyph in it would pass.
        let drawn = symmetric ? enclosedLightPixels(in: ltr, columns: crop) : asymmetric
        XCTAssertGreaterThan(drawn, 0, "No glyph was drawn", file: file, line: line)
        XCTAssertEqual(differing, 0, "Pixels that differ", file: file, line: line)
    }

    /// The near-white pixels between the first and the last shaded one of their
    /// row: a white glyph on a disc, and none on a plain disc.
    private func enclosedLightPixels(in pixels: Pixels, columns: Int) -> Int {
        (0..<pixels.height).reduce(0) { count, y in
            let row = (0..<columns).map { pixels[$0, y] }
            guard let first = row.firstIndex(where: { $0 > 16 }),
                  let last = row.lastIndex(where: { $0 > 16 }) else { return count }
            return count + row[first...last].filter { $0 < 8 }.count
        }
    }

    private struct Pixels {
        let width: Int, height: Int
        let darkness: [UInt8]
        subscript(x: Int, y: Int) -> Int { Int(darkness[y * width + x]) }
    }

    /// The darkness of each pixel over white, at 2x.
    private func render(_ view: some View, _ direction: LayoutDirection) throws -> Pixels {
        let renderer = ImageRenderer(content: view
            .background(Color.white)
            .environment(\.layoutDirection, direction)
            .environment(\.colorScheme, .light))
        renderer.scale = 2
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
