import HoursCore
import Testing

@testable import HoursScreen

/// The list of the other calendars and what takes its place.
struct ListPlaceTests {
    private static let training = CalendarID("Training")

    /// Creates a place on which something is open.
    private func place(_ open: Place.Open) -> Place { place(after: [open]) }

    /// Creates a place on which some things have been tapped one after the other.
    private func place(after taps: [Place.Open]) -> Place {
        Place(today: Day(14, 10, 2_026), after: taps)
    }

    @Test
    func `the list takes the place of a calendar for good and marks it`() {
        let (list, one) = (Place.Open.others(.month), Place.Open.other(Self.training, .month))
        for marking in [place(after: [one, list]), place(after: [list, one, list])] {
            #expect(marking.open == list && marking.marked == .calendar(Self.training))
            #expect(marking.calendarOnStrip == Self.training)
        }
        #expect(place(list).marked == nil && place(list).calendarOnStrip == nil)
        #expect(place(after: [one, list, list]) == place(.hours(.month)))
        #expect(place(after: [one, list, .settings(nil)]).calendarOnStrip == nil)
    }

    @Test
    func `what is open for another length of time goes over to the one that is tapped`() {
        let (list, one) = (Place.Open.others(.month), Place.Open.other(Self.training, .month))
        #expect(place(after: [list, .others(.week)]) == place(.others(.week)))
        #expect(place(after: [list, one, .others(.year)]).open == .others(.year))
        let inYear = Place.Open.other(Self.training, .year)
        #expect(place(after: [one, inYear]) == place(inYear))
        #expect(place(after: [list, one, inYear, inYear]) == place(.others(.year)))
    }
}
