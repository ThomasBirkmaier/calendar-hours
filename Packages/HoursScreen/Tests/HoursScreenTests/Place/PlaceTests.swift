import HoursCore
import Testing

@testable import HoursScreen

struct PlaceTests {
    /// Something that is open and what is open after a change.
    typealias Change = (from: Place.Open?, to: Place.Open?)

    private static let units = Period.Unit.allCases
    private static let training = CalendarID("Training")
    private static let today = Day(14, 10, 2_026)

    /// Creates a place on which something is open.
    private func place(_ open: Place.Open?) -> Place { place(after: [open].compactMap(\.self)) }

    /// Creates the place of today on which some things have been tapped one after the other.
    private func place(after taps: [Place.Open]) -> Place { Place(today: Self.today, after: taps) }

    @Test(
        arguments: [
            (.hours(.week), nil), (.hours(.month), nil), (.hours(.year), nil),
            (.attendance(.month), nil), (.remaining, nil), (.settings(nil), nil),
            // A question closes and the settings stay.
            (.settings(.goal), .settings(nil)),
            // The strip still frames the same month.
            (.others(.week), nil), (.others(.month), .hours(.month)),
            (.other(training, .week), nil), (.other(training, .year), .hours(.year)),
        ] as [Change]
    )
    func `a second tap closes what the first one opened, and nothing else`(change: Change) throws {
        let open = try #require(change.from)
        var place = place(open)
        #expect(place.open == open)
        place.tap(open, today: Self.today)
        #expect(place.open == change.to)
    }

    @Test
    func `the settings close at once, also with a question open`() {
        var place = place(.settings(.targets))
        place.tap(.settings(nil), today: Self.today)
        #expect(place == Place(today: Self.today))
    }

    @Test(
        arguments: [
            [], [.hours(.week)], [.attendance(.month)], [.remaining], [.others(.month)],
            [.others(.week), .other(training, .week)],
        ] as [[Place.Open]]
    )
    func `what was open before the settings is open again after them, in the present week`(
        taps: [Place.Open]
    ) {
        let before = place(after: taps)
        for closing in [Step.tap(.settings(nil)), .back] {
            var place = before
            place.tap(.settings(nil), today: Self.today)
            #expect(place.open == .settings(nil) && place.unit == .year)
            place.move(by: 2, of: place.unit, today: Self.today)
            if closing == .back {
                place.goBack(today: Self.today)
            } else {
                place.tap(.settings(nil), today: Self.today)
            }
            #expect(place == before)
        }
    }

    @Test
    func `a figure below the settings opens and closes them, whatever was open before`() {
        for before in [[], [Place.Open.hours(.month)]] {
            var place = place(after: before + [.settings(.goal)])
            place.move(by: 1, of: place.unit, today: Self.today)
            place.tap(.hours(.month), today: Self.today)
            #expect(place == self.place(.hours(.month)))
        }
    }

    @Test
    func `the settings close the events of a day, and those of a day close the settings`() {
        var place = place(.hours(.week))
        place.show(Self.today)
        place.tap(.settings(nil), today: Self.today)
        #expect(place.shownDay == nil && place.open == .settings(nil))
        place.show(Self.today)
        #expect(place.shownDay == Self.today && place.open == .hours(.week))
    }

    @Test
    func `the events of a calendar take the place of the list, which comes back after them`() {
        let (list, one) = (Place.Open.others(.month), Place.Open.other(Self.training, .month))
        let other = Place.Open.other(CalendarID("Study"), .month)
        #expect(
            place(after: [list, one]).open == one && place(after: [list, other]).open == other
        )
        #expect(place(after: [list, one, one]) == place(list))
        #expect(place(after: [list, one, other, other]) == place(list))
        #expect(place(after: [one, one]) == place(.hours(.month)))
        #expect(place(after: [list, one]).hasList && place(after: [list, .settings(nil)]).hasList)
        #expect(!place(after: [one]).hasList && !place(after: [list, list]).hasList)
    }

    @Test
    func `the list takes the place of a calendar for good`() {
        let (list, one) = (Place.Open.others(.month), Place.Open.other(Self.training, .month))
        #expect(place(after: [one, list]) == place(list))
        #expect(place(after: [list, one, list]) == place(list))
        #expect(place(after: [one, list, list]) == place(.hours(.month)))
    }

    @Test
    func `what is open for another length of time goes over to the one that is tapped`() {
        let (list, one) = (Place.Open.others(.month), Place.Open.other(Self.training, .month))
        #expect(place(after: [list, .others(.week)]) == place(.others(.week)))
        #expect(place(after: [list, one, .others(.year)]) == place(.others(.year)))
        let inYear = Place.Open.other(Self.training, .year)
        #expect(place(after: [one, inYear]) == place(inYear))
        #expect(place(after: [list, one, inYear, inYear]) == place(.others(.year)))
    }

    @Test
    func `what is open says how much time the strip frames`() {
        #expect(place(nil).unit == .week)
        #expect([.remaining, .settings(nil)].map { place($0).unit } == [.month, .year])
        for unit in Self.units {
            let opens = [Place.Open.hours(unit), .attendance(unit), .others(unit)]
            #expect(opens.allSatisfy { place($0).unit == unit })
        }
    }

    @Test
    func `a tap on something else opens it at once`() {
        var place = place(.hours(.month))
        place.show(Self.today)
        place.tap(.hours(.week), today: Self.today)
        #expect(place.open == .hours(.week) && place.shownDay == nil)
    }

    @Test
    func `each step back leads one step nearer to rest`() {
        let one = Place.Open.other(Self.training, .month)
        var place = place(after: [.others(.month), one])
        place.show(Self.today)
        place.showsRules = true
        place.goBack(today: Self.today)
        #expect(place.shownDay == Self.today && !place.showsRules)
        place.goBack(today: Self.today)
        #expect(place.shownDay == nil && place.open == one)
        let opens = (0..<4)
            .map { _ in
                place.goBack(today: Self.today)
                return place.open
            }
        #expect(opens == [.others(.month), .hours(.month), nil, nil])
        #expect(place == Place(today: Self.today))
    }

    @Test
    func `a step back leads from a calendar to the list only when that is open`() {
        var place = place(after: [.other(Self.training, .month), .settings(.goal)])
        let opens = (0..<4)
            .map { _ in
                place.goBack(today: Self.today)
                return place.open
            }
        #expect(opens == [.settings(nil), .other(Self.training, .month), .hours(.month), nil])
    }

    @Test(
        arguments: [
            (nil, .hours(.month)), (.hours(.week), .hours(.month)),
            (.hours(.year), .hours(.month)), (.attendance(.year), .attendance(.month)),
            (.others(.week), .others(.month)),
            (.other(training, .year), .other(training, .month)),
            // These already frame a month or never do.
            (.remaining, .remaining), (.settings(.targets), .settings(.targets)),
        ] as [Change]
    )
    func `another frame keeps open what is open`(change: Change) {
        var place = place(change.from)
        place.frame(.month)
        #expect(place.open == change.to)
    }

    @Test
    func `another frame keeps the list open below a calendar`() {
        let taps = { (unit: Period.Unit) in
            [Place.Open.others(unit), .other(Self.training, unit)]
        }
        var place = place(after: taps(.week))
        place.frame(.year)
        #expect(place == self.place(after: taps(.year)))
    }

    @Test
    func `the settings stay above a year, and what lies below them stays as it was`() {
        let before = place(after: [.hours(.week), .settings(nil)])
        for unit in Self.units {
            var place = before
            place.frame(unit)
            #expect(place == before)
            place.goBack(today: Self.today)
            #expect(place == self.place(.hours(.week)))
        }
    }

    @Test
    func `the frame of weeks shows the hours at rest and the days on site as they are`() {
        var hours = place(.hours(.month))
        hours.show(Self.today)
        hours.frame(.week)
        #expect(hours == Place(today: Self.today))
        var days = place(.remaining)
        days.frame(.week)
        #expect(days.open == .attendance(.week))
    }

    @Test(arguments: units, [-15, -1, 1, 7])
    func `a step moves by what the strip frames, and back again`(unit: Period.Unit, count: Int) {
        for day in Day.weekdays where day.numberInMonth < 6 {
            var place = Place(today: day)
            place.tap(.attendance(unit), today: day)
            place.show(Self.today)
            let before = place.period(unit)
            place.move(by: count, of: place.unit, today: day)
            #expect(place.shownDay == nil && place.period(unit) == before.advanced(by: count))
            #expect(place.day.weekday == .thursday)
            place.move(by: -count, of: place.unit, today: day)
            #expect(place.period(unit) == before && place.day == day)
        }
    }
}
