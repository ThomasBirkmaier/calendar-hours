import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The only one in the line of the other calendars, and the sign at its end")
struct OnlyInLineTests {
    /// Returns a session on a screen of 375 points that reads September 2026.
    private static func september(text: Double) async throws -> TestSession {
        let test = try TestSession(on: Day(16, in: Month(9, of: 2_026)))
        let room = Room(size: Size(width: 375, height: 667), text: text)
        test.session.adapt(to: room, reducesMotion: false)
        await test.follow()
        test.finish(.tap(.hours(.month)))
        return test
    }

    /// Creates a session in which all calendars have a role.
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

    /// Returns whether something stands where only the cross at the end of the line reaches.
    private static func hasCross(_ test: TestSession) throws -> Bool {
        let foot = test.measures.heights.calendars
        let end = CGRect(x: test.measures.columns.right - 10, y: foot - 11, width: 3, height: 2)
        return try drawing(test).isPainted(in: end)
    }

    @Test(arguments: [1, 1.235])
    func `the open titles have the line for themselves, also on a small screen`(
        text: Double
    ) async throws {
        let test = try await Self.september(text: text)
        let lineup = { try #require(test.lineup(of: try test.figures())) }
        let closed = try lineup()
        #expect(closed.hasPeriod && !closed.isAlone && closed.opened == nil)
        #expect(!closed.figures.isEmpty && !closed.figures.contains { $0.id == .work })
        for figure in try #require(try test.figures().others).listed {
            test.finish(figure.step)
            let opened = try lineup()
            #expect(opened.figures.map(\.id) == [figure.id] && opened.opened == figure.id)
            #expect(opened.hasPeriod && opened.room == nil && opened.rest == nil)
        }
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
        #expect(others.all.isEmpty && test.lineup(of: figures)?.figures.map(\.id) == [.work])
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
    func `without other calendars the titles of the work keep the line in a week`() async throws {
        let test = try await Self.workOnly()
        test.finish(.tap(.work(.month)))
        // Nothing else can be chosen, so no sign leads there.
        #expect(test.lineup(of: try test.figures())?.hasChoice == false)
        test.finish(.tap(.hours(.month)))
        let others = try #require(try test.figures().others)
        #expect(others.opened?.id == .work && test.measures.periodOpen == 0)
        #expect(test.measures.strengthOfLine(of: others) == 1)
        #expect(try Self.hasCross(test))
        test.finish(.close)
        #expect(try test.figures().others == nil && !Self.hasCross(test))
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
    func `the chevron at the end turns into a cross as long as something is open`() async throws {
        let test = try TestSession()
        await test.follow()
        let calendar = try #require(try test.figures().others?.all.first)
        let sign = {
            let (right, foot) = (test.measures.columns.right, test.measures.heights.calendars)
            return CGRect(x: right - 11, y: foot - 11, width: 12, height: 12)
        }
        #expect(try Self.drawing(test).isPainted(in: sign()) && !Self.hasCross(test))
        for step in [Step.tap(.others(.week)), calendar.step, .tap(.hours(.month))] {
            test.finish(step)
            #expect(try Self.hasCross(test), "\(step)")
        }
        test.finish(.close)
        #expect(try Self.drawing(test).isPainted(in: sign()) && !Self.hasCross(test))
    }

    @Test
    func `the calendars and the open one stand on the foot of the period`() async throws {
        let test = try TestSession()
        await test.follow()
        for step in [Step.close, .tap(.work(.week)), .tap(.hours(.month))] {
            test.finish(step)
            let (foot, drawing) = (test.measures.heights.calendars, try Self.drawing(test))
            let rows = { CGRect(x: 110, y: foot + $0, width: 80, height: 2) }
            #expect(drawing.isPainted(in: rows(-3)), "\(step)")
            #expect(!drawing.isPainted(in: rows(-15)) && !drawing.isPainted(in: rows(6)))
        }
    }

    @Test
    func `the arms of the chevron go straight to the ends of the cross`() {
        let box = CGRect(x: -7, y: -7, width: 14, height: 14)
        let bounds = { CrossShape(turn: $0).path(in: box).boundingRect }
        #expect(abs(bounds(0).height - 4.6) < 0.001 && abs(bounds(0).width - 9.2) < 0.001)
        #expect(bounds(1).size == CGSize(width: 10, height: 10))
        #expect(bounds(0.5).height > bounds(0).height && bounds(0.5).height < bounds(1).height)
        #expect(bounds(0).midX == 0 && bounds(1).midX == 0)
    }

    @Test
    func `a longer name of the period pushes what stands behind it away at once`() async throws {
        let row = { (name: String, test: TestSession) in
            OthersRow(
                name: name,
                lineup: try #require(test.lineup(of: try test.figures())),
                opened: nil,
                choosing: 0,
                take: nil,
            )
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
}
