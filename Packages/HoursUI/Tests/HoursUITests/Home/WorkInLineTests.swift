import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The word for the work in front of the other calendars")
struct WorkInLineTests {
    /// Returns a session on a screen of 375 points that reads September 2026.
    private static func september(text: Double) async throws -> TestSession {
        let test = try TestSession(on: Day(16, in: Month(9, of: 2_026)))
        let room = Room(size: Size(width: 375, height: 667), text: text)
        test.session.adapt(to: room, reducesMotion: false)
        await test.follow()
        test.finish(.tap(.hours(.month)))
        return test
    }

    /// Creates a session in which all calendars have a role, with a month open.
    private static func workOnly() async throws -> TestSession {
        let source = OfficeSource()
        source.createWork("Review", at: TestClock(.wednesday, hour: 12).now)
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        return test
    }

    /// Draws everything above the strip.
    private static func drawing(_ test: TestSession) throws -> Drawing {
        Drawing(of: try test.homeView(), on: .white, width: 440, height: 860)
    }

    @Test(arguments: [1, 1.235])
    func `it stands between the time and the calendars, also on a small screen`(
        text: Double
    ) async throws {
        let test = try await Self.september(text: text)
        let lineup = { try #require(test.lineup(of: try test.figures())) }
        let closed = try lineup()
        #expect(closed.hasPeriod && closed.work?.isOpen == false && !closed.figures.isEmpty)
        #expect(closed.opened == nil)
        test.finish(try #require(closed.work).step)
        let opened = try lineup()
        #expect(opened.hasPeriod && opened.opened == .work && !opened.figures.isEmpty)
        #expect(opened.figures.allSatisfy { !$0.isOpen })
        // From here a tap opens a calendar, which has its whole name.
        let calendar = try #require(opened.figures.first)
        test.finish(calendar.step)
        let other = try lineup()
        #expect(other.opened == .calendar(calendar.id) && other.room == nil)
        #expect(other.work?.isOpen != true)
    }

    @Test
    func `it stays when a calendar leaves the line, and gives way to a long name`() async throws {
        let test = try await TestSession.club(playing: [1], in: .month)
        let widths = TextWidths()
        func lineup(in space: Double) throws -> OthersLineup {
            let others = try #require(try test.figures().others)
            return try #require(OthersLineup(of: others, in: space, text: 1, widths))
        }
        let opened = try #require(try test.figures().others)
        let work = OthersRow.width(of: try #require(opened.work), text: 1, widths)
        let all = opened.lines.map { OthersRow.width(of: $0, among: opened, text: 1, widths) }
        // The calendars behind the open one leave first, then the work, then the time.
        #expect(try lineup(in: all[0] + work).figures.count == 3)
        let one = try lineup(in: all[2] + work)
        #expect(one.figures.count == 1 && one.work != nil && one.hasPeriod)
        let named = try lineup(in: all[2] + work - 1)
        #expect(named.work == nil && named.hasPeriod && named.room == nil)
        #expect(try !lineup(in: all[2] - 1).hasPeriod)
        // With nothing open it is one of the two that always stand there.
        test.finish(.tap(.hours(.month)))
        let least = try lineup(in: 0)
        #expect(least.work != nil && least.hasPeriod && least.figures.count == 1)
        test.finish(.tap(.hours(.month)))
        let week = try lineup(in: 0)
        #expect(week.work == nil && week.figures.count == 2)
    }

    @Test
    func `without other calendars the line comes and goes with the open month`() async throws {
        let test = try await Self.workOnly()
        #expect(try test.figures().others == nil)
        let foot = test.measures.heights.calendars
        let line = CGRect(x: 20, y: foot - 12, width: 120, height: 12)
        #expect(try !Self.drawing(test).isPainted(in: line))
        test.finish(.tap(.hours(.month)))
        let figures = try test.figures()
        let others = try #require(figures.others)
        #expect(others.all.isEmpty && test.lineup(of: figures)?.line == nil)
        #expect(test.measures.strengthOfLine(of: others) == 1)
        let place = CGRect(
            x: 20,
            y: test.measures.heights.calendars - 12,
            width: 120,
            height: 12,
        )
        #expect(try Self.drawing(test).isPainted(in: place))
        test.session.take(.tap(.hours(.month)))
        test.clock.go(on: 0.02)
        let (now, heights) = (try test.figures(), test.measures.heights)
        #expect(now.others == nil && now.seenOthers != nil && test.measures.periodOpen > 0.9)
        // The hairline above it goes little by little as well.
        let hairline = CGRect(x: 100, y: heights.others - 2, width: 200, height: 4)
        let darkest = try Self.drawing(test).contents(of: hairline).min()
        #expect(try #require(darkest) < 250)
        var last = 1.0
        while test.measures.periodOpen > 0.61 {
            let seen = test.measures.strengthOfLine(of: try test.figures().seenOthers)
            #expect(seen <= last && abs(seen - (test.measures.periodOpen - 0.6) / 0.4) < 0.001)
            last = seen
            test.clock.go(on: 0.01)
        }
        test.rest()
        #expect(test.measures.strengthOfLine(of: others) == 0)
        let top = test.measures.heights.others
        let above = CGRect(x: 100, y: top - 2, width: 200, height: 4)
        #expect(try Self.drawing(test).contents(of: above).allSatisfy { $0 > 250 })
    }

    @Test
    func `the line of other calendars stays while a month closes`() async throws {
        let test = try TestSession()
        await test.follow()
        let others = try #require(try test.figures().others)
        #expect(test.measures.periodOpen == 0)
        #expect(test.measures.strengthOfLine(of: others) == 1)
        #expect(test.measures.strengthOfLine(of: nil) == 1)
    }

    @Test
    func `a longer name of the period pushes it away at once`() async throws {
        let row = { (name: String, test: TestSession) in
            OthersRow(
                name: name,
                lineup: try #require(test.lineup(of: try test.figures())),
                opened: nil,
                closing: 0,
                isSeen: true,
            ) { step in
                Issue.record("Nobody has asked for \(step).")
            }
        }
        // What stands behind texts that get longer does not wait, see `Following`.
        let test = try await Self.september(text: 1)
        let (short, long) = (try row("May", test).changing, try row("September", test).changing)
        #expect(long.count == short.count + 6 && long.hasPrefix("September"))
        // A long name takes the place of the period, which then pushes nothing.
        let club = try await TestSession.club(playing: [1], in: .month)
        let room = Room(size: Size(width: 375, height: 667), text: 1)
        club.session.adapt(to: room, reducesMotion: false)
        club.rest()
        #expect(try row("January", club).changing.hasPrefix("January") == false)
    }

    @Test(arguments: [true, false])
    func `its sign says that it is open`(isAlone: Bool) async throws {
        let test = try await isAlone ? Self.workOnly() : Self.september(text: 1)
        if isAlone { test.finish(.tap(.hours(.month))) }
        let widths = test.session.widths
        let others = try #require(try test.figures().others)
        let end =
            OthersRow.width(ofPeriodIn: others, text: 1, widths) + OthersRow.side
            + widths.width(of: "Work", size: 15, weight: .regular)
        let isSigned = {
            // The next calendar begins right behind it as long as it is not there.
            let left = test.measures.columns.left + end + 9
            let top = test.measures.heights.calendars - 11
            let sign = CGRect(x: left, y: top, width: 8, height: 11)
            return try Self.drawing(test).isPainted(in: sign)
        }
        #expect(try !isSigned())
        let step = try #require(others.work).step
        test.finish(step)
        #expect(try isSigned())
        #expect(try test.figures().others?.work?.isOpen == true)
        test.finish(step)
        #expect(try !isSigned())
    }
}
