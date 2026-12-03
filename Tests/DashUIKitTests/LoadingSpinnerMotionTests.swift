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
import UIKit
import XCTest
@testable import DashUIKit

@MainActor
final class LoadingSpinnerMotionTests: XCTestCase {

    /// A parent that re-renders re-creates the spinner's struct, not its identity.
    func testItKeepsMovingWhenItsParentRerenders() {
        show(Parent()) { update in
            assertMoves("once it has appeared")
            update(Parent(renders: 1))
            assertMoves("after a re-render")
        }
    }

    func testItKeepsMovingWhenItsOwnInputsChange() {
        show(Parent(duration: 86_400)) { update in
            XCTAssertEqual(distinctFrames(), 1, "Steps too slowly to move here")
            update(Parent(duration: 0.6))
            assertMoves("at the new duration")
            update(Parent(duration: 0.6, spokeCount: 8))
            assertMoves("with the new number of spokes")
        }
    }

    func testItMovesAgainAfterItWasRemoved() {
        show(Parent()) { update in
            update(Parent(isShown: false))
            update(Parent())
            assertMoves("when it is back")
        }
    }

    /// A duration no step can be made of draws a ring that stands still.
    func testADurationThatCannotBeSteppedStandsStill() {
        for duration in [Double.infinity, .nan, .greatestFiniteMagnitude] {
            show(Parent(duration: duration)) { _ in
                XCTAssertEqual(distinctFrames(), 1, "\(duration)")
            }
        }
    }

    func testItStopsSteppingWhenItIsRemoved() {
        let steps = Steps()
        show(Parent(steps: steps)) { update in
            XCTAssertGreaterThan(steps.phases.count, 0, "Steps while shown")
            update(Parent(isShown: false, steps: steps))
            let count = steps.phases.count
            spin(0.5)
            XCTAssertEqual(steps.phases.count, count, "Steps after it was removed")
        }
    }

    /// The same step interval with fewer spokes still restarts the stepping, so the head
    /// stays on the ring.
    func testTheHeadStaysOnARingWithFewerSpokes() {
        let steps = Steps()
        show(Parent(duration: 0.75, spokeCount: 12, steps: steps)) { update in
            update(Parent(duration: 0.5, spokeCount: 8, steps: steps))
            steps.phases.removeAll()
            spin(1)
            XCTAssertGreaterThan(steps.phases.count, 8)
            XCTAssertEqual(steps.phases.filter { $0 >= 8 }, [])
        }
    }

    /// A main actor that was busy gets one step afterwards, not every step it missed.
    func testMissedStepsAreNotMadeUp() {
        let steps = Steps()
        show(Parent(duration: 0.6, steps: steps)) { _ in
            Thread.sleep(forTimeInterval: 0.6)
            let count = steps.phases.count
            spin(0.03)
            XCTAssertLessThanOrEqual(steps.phases.count - count, 3)
        }
    }

    /// A duration of zero or less steps no faster than one display frame.
    func testAZeroDurationStepsAtMostOncePerFrame() {
        for duration in [0, -1.0] {
            let steps = Steps()
            show(Parent(duration: duration, steps: steps)) { _ in
                let count = steps.phases.count
                spin(0.5)
                XCTAssertLessThanOrEqual(steps.phases.count - count, 35, "\(duration)")
            }
        }
    }

    /// A ring that shrinks to a duration no step can be made of still draws its head at the
    /// spinner's own brightness, whatever spoke the larger ring had reached.
    func testAShrunkRingThatStandsStillHasNoOverbrightSpoke() {
        for head in [3, 7, 11] {
            let steps = Steps()
            show(Parent(steps: steps)) { update in
                let deadline = Date(timeIntervalSinceNow: 2)
                while steps.phases.last != head, Date() < deadline { spin(0.005) }
                XCTAssertEqual(steps.phases.last, head)
                update(Parent(duration: .infinity, spokeCount: 2, steps: steps))
                // Black at 0.75 opacity at most, on white: no channel darker than 63.
                XCTAssertGreaterThanOrEqual(settledDarkestChannel(), 60, "head \(head)")
            }
        }
    }

    private final class Steps {
        var phases: [Int] = []
    }

    private struct Parent: View {
        var renders = 0
        var duration = 0.6
        var spokeCount = 12
        var isShown = true
        var steps: Steps?
        var body: some View {
            VStack {
                if isShown {
                    spinner
                }
                // White on white: it re-renders the parent without adding dark pixels.
                Text(verbatim: "\(renders)").foregroundStyle(.white)
            }
        }

        private var spinner: LoadingSpinner {
            var spinner = LoadingSpinner(size: 100, color: .black, spokeCount: spokeCount, duration: duration)
            if let steps { spinner.onStep = { steps.phases.append($0) } }
            return spinner
        }
    }

    private var window: UIWindow!

    private func show(_ parent: Parent, _ test: (_ update: (Parent) -> Void) -> Void) {
        let host = UIHostingController(rootView: parent)
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        // A white background, which the pixel check counts on.
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.isHidden = false
        spin(0.5)
        test { host.rootView = $0; spin(0.5) }
        window.isHidden = true
        window = nil
    }

    /// A step every 0.05 s or so: one that stops after a step shows two frames.
    private func assertMoves(_ when: String, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(distinctFrames(), 4, "Moves \(when)", line: line)
    }

    private func distinctFrames() -> Int {
        Set((0..<8).map { _ -> Data in
            spin(0.13)
            return UIGraphicsImageRenderer(bounds: window.bounds).pngData { window.layer.render(in: $0.cgContext) }
        }).count
    }

    /// The darkest channel once two samples 0.1 s apart agree: a spoke the smaller ring
    /// dropped may still be fading out over the spoke that took its place.
    private func settledDarkestChannel(line: UInt = #line) -> UInt8 {
        var darkest = darkestChannel(line: line)
        let deadline = Date(timeIntervalSinceNow: 3)
        while Date() < deadline {
            spin(0.1)
            let next = darkestChannel(line: line)
            if next == darkest { break }
            darkest = next
        }
        return darkest
    }

    private func darkestChannel(line: UInt = #line) -> UInt8 {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.preferredRange = .standard
        format.opaque = true
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image {
            window.layer.render(in: $0.cgContext)
        }
        guard let cgImage = image.cgImage, cgImage.bitsPerComponent == 8, cgImage.bitsPerPixel == 32,
              let data = cgImage.dataProvider?.data,
              let bytes = CFDataGetBytePtr(data) else {
            XCTFail("Not an 8-bit image", line: line)
            return .max
        }
        var darkest = UInt8.max
        for row in 0..<cgImage.height {
            for column in 0..<cgImage.width {
                let pixel = row * cgImage.bytesPerRow + column * cgImage.bitsPerPixel / 8
                // Every byte: alpha is 255 on an opaque window, so it never lowers the result.
                for byte in 0..<4 { darkest = min(darkest, bytes[pixel + byte]) }
            }
        }
        return darkest
    }

    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
    }
}
#endif
