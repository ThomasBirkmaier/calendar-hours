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
    private func place(_ open: Place.Open?) -> Place {
        var place = Place(today: Self.today)
        if let open { place.tap(open) }
        return place
    }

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
        place.tap(open)
        #expect(place.open == change.to)
    }

    @Test
    func `the settings close at once, also with a question open`() {
        var place = place(.settings(.targets))
        place.tap(.settings(nil))
        #expect(place == Place(today: Self.today))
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
        place.shownDay = Self.today
        place.tap(.hours(.week))
        #expect(place.open == .hours(.week) && place.shownDay == nil)
    }

    @Test
    func `each step back leads one step nearer to rest`() {
        var place = place(.other(Self.training, .month))
        place.shownDay = Self.today
        place.showsRules = true
        place.goBack()
        #expect(place.shownDay == Self.today && !place.showsRules)
        place.goBack()
        #expect(place.shownDay == nil)
        let opens = (0..<4)
            .map { _ in
                place.goBack()
                return place.open
            }
        #expect(opens == [.others(.month), .hours(.month), nil, nil])
        #expect(place == Place(today: Self.today))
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
    func `the frame of weeks shows the hours at rest and the days on site as they are`() {
        var hours = place(.hours(.month))
        hours.shownDay = Self.today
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
            place.tap(.attendance(unit))
            place.shownDay = Self.today
            let before = place.period(unit)
            place.move(by: count, today: day)
            #expect(place.shownDay == nil && place.period(unit) == before.advanced(by: count))
            place.move(by: -count, today: day)
            let week = Weeks.first(in: before)
            #expect(place.period(unit) == before && Weeks.number(of: place.day) == week)
            #expect(place.day == day || Weeks.number(of: day) != week)
        }
    }
}
