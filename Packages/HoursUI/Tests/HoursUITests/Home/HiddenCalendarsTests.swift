import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The other calendars while something stands in their place")
struct HiddenCalendarsTests {
    private let test: TestSession

    /// The calendars that are seen now.
    private var seen: OtherCalendars? {
        get throws {
            let figures = try test.figures()
            return test.session.others(of: figures, at: test.clock.now, test.measures)
        }
    }

    init() async throws {
        test = try TestSession()
        await test.follow()
    }

    /// Pulls the open week closed and holds it there.
    private func pullClosed() {
        test.session.drag(.begins(.down))
        test.session.drag(.moves(-900))
    }

    @Test
    func `below a week that a finger closes they are those of this week`() throws {
        let first = try seen
        test.finish(.tap(.hours(.week)))
        #expect(try seen == nil)
        test.finish(.move(1))
        pullClosed()
        #expect(test.measures.strengthOfOthers == 1)
        let held = try #require(try seen)
        #expect(try test.figures().others == nil && held != first)
        test.session.drag(.ends(speed: 0))
        test.rest()
        #expect(test.session.screen.place.open == nil)
        #expect(try test.figures().others == held)
    }

    @Test
    func `in a year without any nothing comes below the week`() throws {
        test.finish(.tap(.hours(.week)))
        test.finish(.move(52))
        pullClosed()
        #expect(test.measures.strengthOfOthers == 1)
        #expect(try seen == nil)
    }

    @Test(arguments: [Place.Open.settings(nil), .settings(.goal), .attendance(.month)])
    func `they fade with the hours that come back`(open: Place.Open) throws {
        let rest = try seen
        test.session.take(.tap(open))
        test.clock.go(on: 0.02)
        #expect(test.measures.strengthOfOthers > 0.2)
        #expect(try test.figures().others == nil)
        #expect(try rest != nil && seen == rest)
        test.rest()
        #expect(try seen == nil)
    }

    @Test(arguments: [Place.Open.settings(nil), .settings(.goal)])
    func `they fade with the hours of the week from which the settings open`(open: Place.Open)
        throws
    {
        test.finish(.move(-1))
        let rest = try seen
        test.session.take(.tap(open))
        test.clock.go(on: 0.02)
        #expect(test.measures.strengthOfOthers > 0.2)
        #expect(try rest != nil && seen == rest)
    }

    @Test
    func `they are those of this week when the settings open while the strip glides in`()
        async throws
    {
        let fresh = try TestSession()
        await fresh.follow { $0.hasColumns }
        fresh.clock.go(on: 0.03)
        fresh.session.take(.tap(.settings(nil)))
        fresh.clock.go(on: 0.02)
        let (moment, measures) = (fresh.clock.now, fresh.measures)
        let others = fresh.session.others(of: try fresh.figures(), at: moment, measures)
        #expect(measures.strengthOfOthers > 0.2)
        #expect(try others != nil && others == test.figures().others)
    }

    @Test
    func `the name of a year without any goes once nothing is open`() {
        test.finish(.tap(.others(.week)))
        test.finish(.move(52))
        let measures = test.measures
        let foot = measures.heights.calendars
        let name = CGRect(x: measures.columns.left, y: foot - 11, width: 40, height: 11)
        func drawing(closing: Step?) -> Drawing {
            let view = OthersView(
                name: "Week 2",
                others: nil,
                lineup: nil,
                closing: closing,
                stage: closing == nil ? .line : .list,
                measures: measures,
            ) {
                Issue.record("Nobody has turned a page.")
            } take: { step in
                Issue.record("Nobody has asked for \(step).")
            }
            return Drawing(of: Board { view }, on: .white, width: 440, height: 860)
        }
        #expect(drawing(closing: .tap(.others(.week))).isPainted(in: name))
        #expect(!drawing(closing: nil).isPainted(in: name))
    }
}
