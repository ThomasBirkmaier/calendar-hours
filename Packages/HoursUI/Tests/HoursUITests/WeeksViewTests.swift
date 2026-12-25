import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The figures and the weeks below them")
struct WeeksViewTests {
    /// Draws the screen for a size of the text, but not what scrolls.
    private static func drawing(_ test: TestSession, text: Double) -> Drawing {
        let room = Room(size: Size(width: 440, height: 860), text: text)
        test.session.adapt(to: room, reducesMotion: false)
        let view = WeeksView(session: test.session) { tap in
            Issue.record("Nobody has asked for \(tap).")
        }
        return Drawing(of: view, on: .white, width: 440, height: 860)
    }

    @Test
    func `the picture gives way to a list when the text is too large for it`() async throws {
        let test = try TestSession()
        await test.follow()
        let figures = CGRect(x: 0, y: 0, width: 440, height: 160)
        let strip = CGRect(x: 0, y: test.measures.heights.strip + 60, width: 440, height: 200)
        let picture = Self.drawing(test, text: 1)
        #expect(picture.isPainted(in: figures) && picture.isPainted(in: strip))
        let list = Self.drawing(test, text: 3)
        #expect(!list.isPainted(in: figures) && !list.isPainted(in: strip))
    }

    @Test
    func `before the window has a size nothing is drawn`() async throws {
        let test = try TestSession()
        await test.follow()
        let room = Room(size: Size(width: 0, height: 0))
        test.session.adapt(to: room, reducesMotion: false)
        let view = WeeksView(session: test.session) { _ in Issue.record("Nobody taps.") }
        let drawing = Drawing(of: view, on: .white, width: 440, height: 860)
        #expect(drawing.foot == 0)
    }
}
