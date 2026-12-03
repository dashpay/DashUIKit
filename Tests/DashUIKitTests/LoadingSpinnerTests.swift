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

@MainActor
final class LoadingSpinnerTests: XCTestCase {

    /// The spokes keep their places and their order around the ring in both directions.
    func testTheSpokesAreTheSameInBothDirections() throws {
        let ltr = try spokes(.leftToRight)
        let rtl = try spokes(.rightToLeft)
        // Otherwise a spinner drawn without its gradient would pass.
        XCTAssertEqual(Set(ltr).count, 12, "Each spoke has its own opacity")
        // One frame shows the direction only through the order of the tail: without this a
        // ring pinned to right-to-left draws the same in both directions and passes. The tail
        // fades counter-clockwise from the head, behind it as it steps clockwise.
        let fromHeadBackward = [ltr[0]] + ltr.dropFirst().reversed()
        XCTAssertEqual(fromHeadBackward, fromHeadBackward.sorted(by: >), "Counter-clockwise from the head, at the top in the first frame")
        XCTAssertEqual(ltr, rtl)
    }

    /// The swap badge turns its icon the same way in both directions: right-to-left would negate
    /// the rotation, so a tap would spin it the other way.
    func testTheSwapBadgeTurnsTheSameWayInBothDirections() throws {
        let badge = ConverterArrowBadge(onSwap: {}).badge(icon: .diagonalUpDown, iconRotation: 45)
        XCTAssertEqual(try darkness(badge, .leftToRight), try darkness(badge, .rightToLeft))
    }

    private func darkness(_ view: some View, _ direction: LayoutDirection) throws -> [UInt8] {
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
        return gray
    }

    /// The darkness of the twelve spokes over white, clockwise from the top.
    private func spokes(_ direction: LayoutDirection) throws -> [UInt8] {
        let renderer = ImageRenderer(content: LoadingSpinner(size: 120, color: .black)
            .background(Color.white)
            .environment(\.layoutDirection, direction))
        let image = try XCTUnwrap(renderer.cgImage)
        let size: CGFloat? = image.width == 120 && image.height == 120 ? 120 : nil
        _ = try XCTUnwrap(size, "The samples below count on 120×120, not \(image.width)×\(image.height)")
        var gray = [UInt8](repeating: 255, count: image.width * image.height)
        try gray.withUnsafeMutableBytes { buffer in
            let context = try XCTUnwrap(CGContext(
                data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: image.width, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return (0..<12).map { index in
            let angle = Double(index) * .pi / 6
            let x = Int(60 + 45 * sin(angle)), y = Int(60 - 45 * cos(angle))
            return 255 - gray[y * image.width + x]
        }
    }
}
#endif
