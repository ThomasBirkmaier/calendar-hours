import AppKit
import Testing

@testable import HoursUI

@MainActor
@Suite("The window of the settings on its display")
struct SettingsAnchorTests {
    private let anchor = SettingsAnchor()
    private let window = NSWindow(
        contentRect: CGRect(x: 0, y: 0, width: 440, height: 300),
        styleMask: [.titled],
        backing: .buffered,
        defer: true,
    )
    private let display: CGRect

    init() throws {
        window.isReleasedWhenClosed = false
        display = try #require(NSScreen.main?.visibleFrame)
        // Its lower edge lies 100 above that of the display.
        window.setFrameOrigin(CGPoint(x: display.minX + 50, y: display.minY + 100))
        anchor.watch(window)
    }

    /// Makes the window higher or lower as the system does, which holds its upper edge.
    private func grow(by height: Double) {
        var frame = window.frame
        frame.size.height += height
        frame.origin.y -= height
        window.setFrame(frame, display: false)
    }

    @Test
    func `a question that has room moves nothing`() {
        let top = window.frame.maxY
        grow(by: 90)
        #expect(window.frame.maxY == top && window.frame.minY == display.minY + 10)
    }

    @Test
    func `it moves up as far as it has to, and back when the question closes`() {
        let start = window.frame
        for height in [60.0, 60, 60] { grow(by: height) }
        #expect(window.frame.minY == display.minY + 10)
        #expect(window.frame.maxY == start.maxY + 90)
        for height in [-60.0, -60, -60] { grow(by: height) }
        #expect(window.frame == start)
    }

    @Test
    func `where the person puts it, it stays`() {
        grow(by: 180)
        window.setFrameOrigin(CGPoint(x: display.minX + 80, y: display.minY + 200))
        let top = window.frame.maxY
        grow(by: -180)
        #expect(window.frame.maxY == top && window.frame.minX == display.minX + 80)
    }

    @Test
    func `closed with an open question, it goes back to where the person has put it`() {
        let start = window.frame
        grow(by: 180)
        #expect(window.frame.maxY == start.maxY + 90)
        anchor.end()
        #expect(window.frame.maxY == start.maxY)
    }

    @Test
    func `opened too low, it moves up and goes back once it is closed`() {
        anchor.end()
        window.setFrameOrigin(CGPoint(x: display.minX + 50, y: display.minY - 40))
        let top = window.frame.maxY
        anchor.watch(window)
        #expect(window.frame.minY == display.minY + 10)
        anchor.end()
        #expect(window.frame.maxY == top)
    }

    @Test
    func `once it is closed, nothing holds it any more`() {
        anchor.end()
        grow(by: 180)
        #expect(window.frame.minY == display.minY - 80)
    }

    @Test
    func `the text takes only a part of a low display`() throws {
        let height = try #require(NSScreen.main?.frame.height)
        #expect(anchor.highest == SettingsAnchor.highest(of: height))
        #expect(SettingsAnchor.highest(of: 800) == 576 && SettingsAnchor.highest(of: 900) == 640)
    }
}
