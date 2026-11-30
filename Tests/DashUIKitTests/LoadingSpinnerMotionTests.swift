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

    private struct Parent: View {
        var renders = 0
        var duration = 0.6
        var spokeCount = 12
        var isShown = true
        var body: some View {
            VStack {
                if isShown {
                    LoadingSpinner(size: 100, color: .black, spokeCount: spokeCount, duration: duration)
                }
                Text(verbatim: "\(renders)")
            }
        }
    }

    private var window: UIWindow!

    private func show(_ parent: Parent, _ test: (_ update: (Parent) -> Void) -> Void) {
        let host = UIHostingController(rootView: parent)
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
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

    private func spin(_ seconds: TimeInterval) {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
    }
}
#endif
