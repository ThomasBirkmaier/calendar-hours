import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The calendars that can be chosen", .timeLimit(.minutes(1)))
struct CalendarsViewTests {
    @Test
    func `what the first commute calendar does is never cut and stands above the names`()
        async throws
    {
        let test = try TestSession { $0.countDaysOnSite(false) }
        await test.follow()
        guard case .calendars(let page) = try test.ask(.calendars(.commute)) else {
            Issue.record("The question for the commute calendar is not open.")
            return
        }
        #expect(page.explanation != nil && page.choices.content?.first?.name == "Commute")
        let view = CalendarsView(page: page, explanation: page.explanation) { _ in
            Issue.record("Nobody taps while something is drawn.")
        }
        let drawing = Drawing(
            of: view.fixedSize(horizontal: false, vertical: true),
            on: .white,
            width: 362,
            height: 600,
        )
        let feet = drawing.feet(from: 0, to: 100)
        let lines = feet.prefix { $0 < 8 + 3 * 19 }.count
        #expect(lines > 1)
        // The name stands in the first row below the explanation.
        #expect(feet.dropFirst(lines).first == 8 + 19 * lines + 10 + 27)
    }
}
