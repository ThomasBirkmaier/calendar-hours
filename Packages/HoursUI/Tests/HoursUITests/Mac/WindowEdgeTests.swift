import AppKit
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("A window whose edge moves", .timeLimit(.minutes(1)))
struct WindowEdgeTests {
    private let test: TestSession
    private let host: NSHostingView<MainWindow>

    /// How wide everything is drawn.
    private var width: Double {
        test.session.measures(at: test.clock.now, density: 2).width
    }

    init() async throws {
        test = try TestSession()
        let window = WindowState(clock: ContinuousClock())
        host = NSHostingView(rootView: MainWindow(session: test.session, window: window))
        await test.follow()
    }

    /// Makes the window as wide as a hand or the system does.
    private func drag(to width: Double) async throws {
        host.frame = CGRect(x: 0, y: 0, width: width, height: 700)
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(20))
        host.layoutSubtreeIfNeeded()
    }

    @Test
    func `the picture knows that a title bar has the name of the week`() async throws {
        #expect(!test.session.screen.room.hasTitleBar)
        try await drag(to: 440)
        #expect(test.session.screen.room.hasTitleBar)
    }

    // The picture of the wider window must not hold the narrower one open.
    @Test(arguments: [
        [1_024.0, 400], [1_024, 1_014, 1_004, 994], [440, 430, 420, 400], [500, 1_200, 600],
    ])
    func `everything is drawn for the width that the window has now`(
        widths: [Double]
    ) async throws {
        for next in widths {
            try await drag(to: next)
            #expect(width == next)
        }
    }
}
