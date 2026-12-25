import CoreGraphics
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("What is seen of the days of an opened week")
struct OpenWeekTests {
    private static let ground = TonePalette(.light, .standard).ground

    private let test: TestSession

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Draws the home screen of a session above its strip.
    private static func drawing(of test: TestSession) throws -> Drawing {
        let view = HomeView(
            figures: try test.figures(),
            week: try test.drawing(),
            frames: test.session.frames(at: test.clock.now),
            open: test.session.screen.place.open,
            measures: test.measures,
        ) { _ in
            Issue.record("Nobody taps.")
        }
        return Drawing(of: view, on: ground, width: 440, height: 860)
    }

    @Test
    func `each day writes its name and its hours on the foot of its row`() throws {
        test.finish(.tap(.hours(.week)))
        let drawing = try Self.drawing(of: test)
        let rows = try test.drawing().rows
        #expect(rows.count == 5)
        for row in rows {
            let foot = row.weekday.spot.top
            #expect(foot > row.box.top && foot < CGRect(row.box).maxY)
            let texts = [
                CGRect(x: row.weekday.spot.left, y: foot - 11, width: 30, height: 11),
                CGRect(x: row.number.spot.left - 16, y: foot - 11, width: 16, height: 11),
                CGRect(x: row.hours.spot.left - 30, y: foot - 12, width: 30, height: 12),
            ]
            #expect(texts.allSatisfy(drawing.isPainted(in:)), "\(row.id)")
            // Nothing goes over the edge behind the hours.
            let edge = CGRect(x: row.hours.spot.left + 1, y: foot - 12, width: 20, height: 12)
            #expect(!drawing.isPainted(in: edge), "\(row.id)")
        }
    }

    @Test
    func `the frame, the difference and the chevron come with the days`() throws {
        let measures = test.measures
        let line = measures.columns.line
        let rest = try Self.drawing(of: test)
        let side = CGRect(x: 6, y: 40, width: 5, height: 20)
        test.finish(.tap(.hours(.week)))
        let open = try Self.drawing(of: test)
        // The frame is thinner than a point.
        #expect(Set(rest.contents(of: side)).count == 1)
        #expect(Set(open.contents(of: side)).count > 1)
        let foot = test.measures.heights.figure
        #expect(open.isPainted(in: CGRect(x: line - 50, y: foot - 12, width: 30, height: 12)))
        // The difference keeps its distance from the frame.
        #expect(!open.isPainted(in: CGRect(x: line - 18, y: foot - 12, width: 15, height: 12)))
    }

    @Test
    func `the cause goes as soon as the days open`() async throws {
        let cause = try TestSession { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await cause.follow()
        let place = try #require(try cause.drawing().note?.texts.first?.place)
        let word = CGRect(x: 340, y: place.spot.top - 12, width: 90, height: 12)
        #expect(try Self.drawing(of: cause).isPainted(in: word))
        cause.finish(.tap(.hours(.week)))
        #expect(try cause.drawing().note == nil)
        // The week still says nothing of days on site there.
        #expect(try cause.figures().week.difference.content == nil)
    }
}
