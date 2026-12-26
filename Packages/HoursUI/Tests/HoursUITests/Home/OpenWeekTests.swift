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
        Drawing(of: try test.homeView(), on: ground, width: 440, height: 860)
    }

    /// Returns the area between the hours of an open week and its first day.
    private static func aboveDays(of test: TestSession) throws -> CGRect {
        let head = test.measures.heights.figure + 15 + test.measures.heightOfCommute
        let first = try #require(try test.drawing().rows.first)
        return CGRect(x: 20, y: head, width: 400, height: first.box.top - head)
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
    func `the difference and the chevron come only when the days have nearly opened`() throws {
        test.session.take(.tap(.hours(.week)))
        var strengths: [Bool] = []
        while test.measures.opening < 0.99 {
            test.clock.go(on: 0.04)
            let measures = test.measures
            let foot = measures.heights.figure
            let place = CGRect(
                x: measures.columns.line - 50,
                y: foot - 12,
                width: 30,
                height: 12,
            )
            let isSeen = try Self.drawing(of: test).isPainted(in: place)
            if measures.opening < WeekDifference.comes.lowerBound { #expect(!isSeen) }
            strengths.append(isSeen)
        }
        #expect(strengths.first == false && strengths.last == true)
    }

    @Test
    func `the cause goes when the days open, and nothing takes its place`() async throws {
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
        test.finish(.tap(.hours(.week)))
        let above = try Self.aboveDays(of: test)
        let areas = try [cause, test].map { try Self.drawing(of: $0).contents(of: above) }
        #expect(areas[0] == areas[1])
        // The hours are absent, so there is nothing to compare with the target.
        #expect(try cause.figures().week.difference.content == nil)
    }

    @Test
    func `texts without a bar stand in the middle of their row, however high it is`() async throws {
        let cause = try TestSession { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await cause.follow()
        let row = try cause.figures().month
        #expect(row.line == nil)
        // Returns how far they stand below the place of texts with a bar.
        func way() -> Double {
            let (measures, place) = (cause.measures, cause.measures.month)
            return measures.foot(of: \.figure, row, in: place) - place.height(of: \.figure)
        }
        // The hours of a month or a year give their row a line more, but no text moves for it.
        for open in [nil, Step.tap(.hours(.month)), .tap(.hours(.year))] {
            if let open { cause.finish(open) }
            #expect(abs(way() - 17.5) < 0.01)
        }
        cause.finish(.tap(.hours(.year)))
        for open in [Step.tap(.hours(.week)), .tap(.others(.week))] {
            cause.finish(open)
            #expect(abs(way() - 6.5) < 0.01)
            cause.finish(open)
        }
    }
}
