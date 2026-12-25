import Foundation
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// Creates a session with some events of an hour in the week of Wednesday, 13 January 2027.
    ///
    /// - Parameters:
    ///   - title: The title of the first event.
    ///   - count: How many events there are, one after another from 7:00 on.
    ///   - day: How many days after the Wednesday they are.
    /// - Returns: The session at rest, with the opened week.
    /// - Throws: An error when the session cannot store its settings.
    static func office(
        _ title: String,
        and count: Int,
        on day: Int = 0,
    ) async throws -> TestSession {
        let source = OfficeSource()
        let start = TestClock(.wednesday, hour: 7).now + Double(day) * 86_400
        source.createWork(title, at: start)
        for hour in 1..<max(count, 1) {
            source.createWork("Workshop", at: start + Double(hour) * 3_600)
        }
        let test = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await test.follow { !$0.picture.isEmpty }
        test.rest()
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
