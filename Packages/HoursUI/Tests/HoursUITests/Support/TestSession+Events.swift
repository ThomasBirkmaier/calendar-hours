import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// Where the events of the open calendar stand now.
    var eventGrid: EventGrid {
        session.eventGrid(of: session.screen.place.unit, at: clock.now)
    }

    /// Creates a session in which a club with a long name has a match at noon on some days, counted
    /// from Wednesday, 13 January 2027, and opens its events.
    ///
    /// - Parameters:
    ///   - days: The days with a match. There is always one on the Wednesday.
    ///   - unit: The length of the period whose events are open.
    ///   - title: The title of a match.
    /// - Returns: The session at rest.
    /// - Throws: `ExpectationFailedError` when there is no such club.
    static func club(
        playing days: [Int],
        in unit: Period.Unit,
        _ title: String = "Match",
    ) async throws -> TestSession {
        let source = OfficeSource(clubs: 3)
        let noon = TestClock(.wednesday, hour: 12).now
        for day in days { source.createMatch(title, at: noon + Double(day) * 86_400) }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        if unit != .week { test.finish(.tap(.hours(unit))) }
        let calendars = try #require(try test.figures().others).all
        test.finish(try #require(calendars.first { $0.name.count > 20 }).step)
        return test
    }

    /// Returns the events of the calendar that is open now.
    func events() throws -> OpenEvents {
        let (figures, now) = (try figures(), clock.now)
        let lineup = figures.others.flatMap { measures.lineup(of: $0, session.widths) }
        return try #require(
            session.events(of: figures, at: now, isNamed: lineup?.room != nil)
        )
    }

    /// Returns which events are seen now, once everything rests.
    func plan() throws -> EventsPlan {
        EventsPlan(for: try events(), text: 1, session.widths)
    }
}
