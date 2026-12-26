import AppKit
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where the window of the settings finds the one with the figures")
struct SettingsSpotOfSessionTests {
    @Test
    func `all places are told from above`() async throws {
        let test = try TestSession()
        await test.follow()
        WideWindow.page.open(test)
        #expect(SettingsSpot(test.session) == nil)
        let screen = try #require(NSScreen.screens.first)
        let window = NSWindow(
            contentRect: CGRect(x: 80, y: 90, width: 860, height: 600),
            styleMask: [.titled],
            backing: .buffered,
            defer: true,
        )
        window.isReleasedWhenClosed = false
        window.identifier = NSUserInterfaceItemIdentifier(MainWindow.id)
        let spot = try #require(SettingsSpot(test.session))
        let (height, frame) = (screen.frame.height, window.frame)
        #expect(spot.figures.minY == height - frame.maxY && spot.figures.size == frame.size)
        #expect(spot.display.maxY == height - screen.visibleFrame.minY)
        // The content begins below the title bar.
        let content = height - 90 - 600.0
        let session = test.session
        let foot = session.screen.room.footOfTimes(session.screen.pose(at: session.restsFrom))
        #expect(spot.times == content + foot && foot > 0)
    }
}
