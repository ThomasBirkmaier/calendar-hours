import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What closes the sheet with the events of a day of the opened week.
struct DaySheetTests {
    private let today = Day(14, 10, 2_026)

    @Test(
        arguments: [
            .hours(.week), .hours(.month), .attendance(.week), .others(.week),
            .other(CalendarID("Training"), .week),
        ] as [Place.Open]
    )
    func `a tap beside the sheet of a day only takes the sheet away`(target: Place.Open) {
        let week = Place(today: today, after: [.hours(.week)])
        var place = week
        place.show(today)
        place.tap(target, today: today)
        #expect(place == week)
        place.tap(target, today: today)
        #expect(place.open == (target == .hours(.week) ? nil : target))
    }

    @Test
    func `a tap beside the sheet of a day closes it, and one on another row takes it there`() {
        var week = Screen.on()
        week.take(.tap(.hours(.week)), at: start)
        // On the strip that is also the week that is read already.
        let beside = [Step.visit(week: Weeks.number(of: week.today)), .tap(.hours(.month)), .back]
        for step in beside {
            var screen = week
            screen.take(.day(screen.today), at: start)
            screen.take(step, at: start)
            #expect(screen.place == week.place)
        }
        week.take(.day(week.today), at: start)
        week.take(.day(Day(13, 10, 2_026)), at: start)
        #expect(week.place.open == .hours(.week) && week.place.shownDay == Day(13, 10, 2_026))
    }

    @Test
    func `in a list the events of a day cover nothing, so a tap beside them opens at once`() {
        var screen = Screen.on()
        screen.adapt(to: Room(size: screen.room.size, text: 3), at: start)
        screen.take(.tap(.hours(.week)), at: start)
        screen.take(.day(screen.today), at: start)
        screen.take(.tap(.hours(.month)), at: start)
        #expect(screen.place.open == .hours(.month) && screen.place.shownDay == nil)
    }
}
