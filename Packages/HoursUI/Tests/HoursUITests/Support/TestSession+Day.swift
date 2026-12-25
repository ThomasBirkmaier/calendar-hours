import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// Creates a session with events of an hour on Wednesday, 13 January 2027.
    ///
    /// - Parameters:
    ///   - title: The title of the first event.
    ///   - count: How many events there are, one after another from 7:00 on.
    /// - Returns: The session at rest, with the opened week.
    /// - Throws: An error when the session cannot store its settings.
    static func office(_ title: String, and count: Int) async throws -> TestSession {
        try await office([title] + Array(repeating: "Workshop", count: count - 1), daysLater: 0)
    }

    /// Creates a session with events of an hour on a day after Wednesday, 13 January 2027.
    ///
    /// - Parameters:
    ///   - titles: The titles of the events, one after another from 7:00 on.
    ///   - days: How many days after the Wednesday they are.
    /// - Returns: The session at rest, with the opened week.
    /// - Throws: An error when the session cannot store its settings.
    static func office(_ titles: [String], daysLater days: Int) async throws -> TestSession {
        let source = OfficeSource()
        let start = TestClock(.wednesday, hour: 7 + days * 24).now
        for (hour, title) in titles.enumerated() {
            source.createWork(title, at: start + Double(hour) * 3_600)
        }
        return try await opened(source) { OfficeSource.choose(in: &$0) }
    }

    /// Creates a session with some hours of work on Wednesday, 13 January 2027, which is a day of
    /// vacation.
    static func dayOff(with titles: [String]) async throws -> TestSession {
        let source = OfficeSource(clubs: 1)
        for (hour, title) in titles.enumerated() {
            source.createWork(title, at: TestClock(.wednesday, hour: 7 + hour).now)
        }
        return try await opened(source) { settings in
            OfficeSource.choose(in: &settings)
            source.createDayOff(on: .wednesday, in: &settings)
        }
    }

    /// Creates a session at rest whose week is open.
    private static func opened(
        _ source: OfficeSource,
        _ edit: @escaping (inout SettingsDocument) -> Void,
    ) async throws -> TestSession {
        let test = try TestSession(source: source, edit)
        await test.follow { !$0.picture.isEmpty }
        test.rest()
        test.finish(.tap(.hours(.week)))
        return test
    }

    /// Creates a session with the invented calendars at rest, whose week is open.
    static func opened() async throws -> TestSession {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        return test
    }

    /// Opens the events of a day of the opened week, or closes them.
    func touch(_ day: Weekday) throws {
        let rows = try drawing().rows
        finish(.day(try #require(rows.first { $0.id.weekday == day }).id))
    }

    /// Returns the day whose events are open now, or nil.
    func openDay() throws -> OpenDay? {
        session.openDay(of: try figures(), in: try drawing(), measures)
    }
}
