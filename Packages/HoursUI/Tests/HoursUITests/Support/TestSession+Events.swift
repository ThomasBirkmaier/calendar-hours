import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// Where the titles stand now.
    var eventGrid: EventGrid {
        session.eventGrid(of: session.screen.place.unit, at: clock.now)
    }

    /// Creates a session in which a club with a long name has a match at noon on some days, counted
    /// from Wednesday, 13 January 2027, and opens its titles.
    ///
    /// - Parameters:
    ///   - days: The days with a match. There is always one on the Wednesday.
    ///   - unit: The length of the period whose titles are open.
    /// - Returns: The session at rest.
    /// - Throws: `ExpectationFailedError` when there is no such club.
    static func club(playing days: [Int], in unit: Period.Unit) async throws -> TestSession {
        try await club(with: ["Match": days], in: unit)
    }

    /// Creates a session in which a club with a long name has events of an hour at noon, and opens
    /// its titles.
    ///
    /// - Parameters:
    ///   - events: The days of each title, counted from Wednesday, 13 January 2027. There is always
    ///     a “Match” on the Wednesday.
    ///   - unit: The length of the period whose titles are open.
    /// - Returns: The session at rest.
    /// - Throws: `ExpectationFailedError` when there is no such club.
    static func club(
        with events: [String: [Int]],
        in unit: Period.Unit,
    ) async throws -> TestSession {
        let source = OfficeSource(clubs: 3)
        let noon = TestClock(.wednesday, hour: 12).now
        for (title, days) in events {
            for day in days { source.createMatch(title, at: noon + Double(day) * 86_400) }
        }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        if unit != .week { test.finish(.tap(.hours(unit))) }
        let calendars = try #require(try test.figures().others).all
        test.finish(try #require(calendars.first { $0.name.count > 20 }).step)
        return test
    }

    /// Returns the titles that are open now.
    func events() throws -> OpenEvents {
        let (figures, now) = (try figures(), clock.now)
        let isNamed = lineup(of: figures)?.room != nil
        return try #require(session.events(of: figures, at: now, isNamed: isNamed))
    }

    /// Returns the rows of the titles that are open now.
    func titles() throws -> [TitleRow] { try #require(try events().page.titles.content) }

    /// Opens or closes a title.
    func finish(title: String) {
        finish(.title(EventTitle(title)))
    }

    /// Returns which rows are seen now, once everything rests.
    func plan() throws -> EventsPlan {
        EventsPlan(for: try events(), text: 1, session.widths)
    }

    /// Returns the titles that the list makes when some rows lie above what is seen.
    func made(near rows: Int...) throws -> MadeTitles {
        let places = rows.isEmpty ? [0] : rows
        return MadeTitles(
            of: try events(),
            near: places,
            from: places[0],
            text: 1,
            session.widths,
        )
    }
}
