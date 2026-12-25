import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The hours in the list for large text")
struct HoursLinesTests {
    /// Returns the feet of the lines in which the hours of the week stand.
    private static func feet(of test: TestSession, in width: Int = 350) async throws -> [Int] {
        await test.follow()
        let lines = HoursLines(
            hours: try test.figures().week.hours,
            style: .largeTitle,
            weight: .medium,
        )
        let stack = VStack(alignment: .leading, spacing: 0) { lines }
        return Drawing(of: stack, on: .white, width: width, height: 200).feet(from: 0, to: width)
    }

    /// Returns a session whose calendar for days off is missing, so that there is no target.
    private static func withoutTarget() throws -> TestSession {
        try TestSession { settings in
            let calendar = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: calendar, at: .now)
        }
    }

    @Test
    func `a target stands below the hours, but a unit behind them`() async throws {
        #expect(try await Self.feet(of: try TestSession()).count == 2)
        #expect(try await Self.feet(of: try Self.withoutTarget()).count == 1)
    }

    @Test
    func `a unit without room behind the hours stands below them`() async throws {
        #expect(try await Self.feet(of: try Self.withoutTarget(), in: 66).count == 2)
    }
}
