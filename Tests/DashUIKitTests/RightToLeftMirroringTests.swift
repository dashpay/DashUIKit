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
                try assertMirrors(glyph(of: NavigationBarElement.back.icon))
        try assertMirrors(glyph(of: NavigationBarCircleIcon(DashIcon.NavigationBar.back.source)))
    }

    func testTheIconsThatPointAlongTheLineMirror() throws {
        try assertMirrors(DashIcon.Features.selectedList.image)
        try assertMirrors(DashIcon.Menu.logout.image)
    }

    func testTheConverterCardDisclosureChevronMirrors() throws {
        let card = ConverterCard(
            fromItem: ConverterCardItem(icon: nil, title: "A", onTap: {}),
            toItem: ConverterCardItem(icon: nil, title: "B", onTap: {}))
            .frame(width: 320)
        // 24pt: the padding and the chevron, without the text, which never mirrors.
        try assertMirrors(card, trailingWidth: 48)
    }

    // MARK: - Rendering

    private func glyph(of icon: some View) -> some View {
        icon.frame(width: 14, height: 14).clipped()
    }

    private func assertMirrors(
        _ view: some View, trailingWidth: Int? = nil, file: StaticString = #filePath, line: UInt = #line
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
    }

    private struct Pixels {
        let width: Int, height: Int
        let darkness: [UInt8]
        subscript(x: Int, y: Int) -> Int { Int(darkness[y * width + x]) }
    }

    /// The darkness of each pixel over white, at 2x: the 7pt glyph in the 34pt
    /// circle starts at 13.5pt, between two pixels at 1x.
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
