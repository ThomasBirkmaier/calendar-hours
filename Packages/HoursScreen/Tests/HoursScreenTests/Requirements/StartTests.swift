import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the app shows when it starts and when the person comes back to it.
struct StartTests {
    @Test(arguments: [13, 17])
    func `[SR-09f5de7985f6/AK-wpxd] [SR-09f5de7985f6/AK-brhh] the start shows the week of today`(
        number: Int
    ) {
        let screen = Screen.on(Day(number, 1, 2_027))
        #expect(screen.place.unit == .week && screen.place.open == nil)
        #expect(screen.period(.week, at: start).days == Day(11, 1, 2_027)...Day(17, 1, 2_027))
        #expect(screen.names([.week], at: start) == ["This week", "11 – 17 Jan"])
    }

    @Test
    func `[SR-09f5de7985f6/AK-fgdj] a week starts on Monday in the United States as well`() {
        let screen = Screen.on(Day(17, 1, 2_027))
        #expect(screen.period(.week, at: start).days == Day(11, 1, 2_027)...Day(17, 1, 2_027))
        #expect(
            screen.names([.week], at: start, .american) == ["This week", "Jan 11 – 17"]
        )
    }

    @Test
    func `[SR-09f5de7985f6/AK-jg0z] another day starts in the current week`() {
        var screen = Screen.on(Day(15, 1, 2_027))
        screen.take(.tap(.hours(.month)), at: start - 9)
        screen.comeBack(on: Day(18, 1, 2_027), at: start)
        #expect(screen.place.unit == .week && screen.place.open == nil)
        #expect(screen.pose(at: start) == Pose(at: screen.place))
        #expect(screen.period(.week, at: start).days == Day(18, 1, 2_027)...Day(24, 1, 2_027))
        #expect(screen.names([.week], at: start) == ["This week", "18 – 24 Jan"])
    }

    @Test
    func `[SR-09f5de7985f6/AK-z69y] the same day goes on where it was`() {
        var screen = Screen.on(Day(15, 1, 2_027))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.comeBack(on: Day(15, 1, 2_027), at: start)
        #expect(screen.place.open == .hours(.year))
        #expect(screen.pose(at: start) == Pose(at: screen.place))
        #expect(screen.names([.year], at: start) == ["2027"])
    }

    @Test
    func `[SR-09f5de7985f6/AK-xd7c] an earlier day in another time zone is another day`() {
        var screen = Screen.on(Day(15, 1, 2_027))
        screen.take(.tap(.hours(.year)), at: start - 9)
        screen.comeBack(on: Day(14, 1, 2_027), at: start)
        #expect(screen.place.unit == .week && screen.place.open == nil)
        #expect(screen.names([.week], at: start) == ["This week", "11 – 17 Jan"])
    }
}
