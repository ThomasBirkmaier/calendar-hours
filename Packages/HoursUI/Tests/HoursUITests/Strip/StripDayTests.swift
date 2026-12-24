import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where a tap in the grid of days leads")
struct StripDayTests {
    private let test: TestSession
    private let hand: Hand

    init() throws {
        test = try TestSession()
        hand = Hand(on: test, obeys: true)
    }

    @Test(arguments: [Day.january(11), .january(15), .january(21)])
    func `a tap on a day behind the rate of a week leads to its hours`(day: Day) {
        test.session.take(.tap(.attendance(.week)))
        test.rest()
        hand.tap(test.spot(of: day))
        test.rest()
        #expect(test.session.screen.place.open == .hours(.week))
        #expect(test.days.contains(day))
    }

    @Test
    func `behind the hours of a month the same tap only goes to the week`() {
        test.session.take(.tap(.hours(.month)))
        test.rest()
        hand.tap(test.spot(of: .january(21)))
        test.rest()
        #expect(test.session.screen.place.open == .hours(.month))
        #expect(test.session.screen.place.shownDay == nil)
        #expect(test.days == Day.january(18)...Day.january(24))
    }
}
