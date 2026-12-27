import Foundation
import HoursCore
import Testing

@Suite("Access, calendars and events of one moment")
struct SnapshotTests {
    private static let week = Period(.week, containing: .monday).days

    /// The questions of a look at one range are for the access, the calendars, the events, and then
    /// for the calendars and the access again.
    private let store = ChangingStore()
    private let clock = DayClock(timeZone: .current)

    init() {
        store.content.add("Review", on: .monday, at(9)..<at(10))
        store.content.add("Project", on: .friday, at(9)..<at(12))
    }

    private func snapshot(of days: ClosedRange<Day>...) -> Snapshot {
        Snapshot(of: days, clock: clock, at: clock.start(of: .wednesday), in: store)
    }

    @Test
    func `a snapshot tells what it was asked for and what the store holds`() {
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.time == clock.start(of: .wednesday))
        #expect(snapshot.clock == clock)
        #expect(snapshot.days == [Self.week])
        #expect(snapshot.access == .granted)
        #expect(snapshot.calendars == store.content.calendars)
        #expect(snapshot.events == store.content.events)
        #expect(store.intervals == [clock.interval(of: Self.week)])
    }

    @Test(arguments: [CalendarAccess.undecided, .denied])
    func `without access nothing is asked, as that could already ask the user`(
        access: CalendarAccess
    ) {
        store.content.access = access
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.access == access)
        #expect(snapshot.calendars.isEmpty)
        #expect(snapshot.events.isEmpty)
        #expect(store.questions == 1)
    }

    @Test
    func `an event that touches several of the ranges is there once`() {
        store.content.events = []
        store.content.add("Release", on: .tuesday, at(22)..<at(26))
        store.content.add("Audit", on: .monday, at(9)..<at(24 * 4 + 9))
        store.content.add("Trade fair", at: .allDay(.wednesday ... .friday))
        let snapshot = snapshot(
            of: .monday ... .tuesday,
            .wednesday ... .wednesday,
            .friday ... .saturday,
        )
        #expect(snapshot.events.map(\.title.text) == ["Release", "Audit", "Trade fair"])
        #expect(snapshot.allDayEvents.map(\.title.text) == ["Trade fair"])
    }

    @Test
    func `an event at the border of two ranges belongs to the day it starts on`() {
        store.content.events = []
        store.content.add("Late shift", on: .tuesday, at(22)..<at(24))
        store.content.add("Early shift", on: .wednesday, at(0)..<at(6))
        store.content.add("Call", on: .thursday, at(0)..<at(0))
        let snapshot = snapshot(of: .monday ... .tuesday, .wednesday ... .wednesday)
        #expect(snapshot.events.map(\.title.text) == ["Late shift", "Early shift"])
    }

    @Test
    func `an event that ends when the days start is not among them`() {
        store.content.events = []
        store.content.add("Late shift", on: Day.monday.advanced(by: -1), at(22)..<at(24))
        #expect(snapshot(of: Self.week).events.isEmpty)
    }

    @Test
    func `a range of many years has the events of all of them, each one once`() {
        let years = (2_026...2_036).map { Period(.year, containing: Month(1, of: $0).first).days }
        let days = years[0].lowerBound...years[10].upperBound
        store.content.events = []
        store.content.add("Contract", at: .allDay(days))
        for year in years {
            store.content.add("Review", on: year.upperBound, at(9)..<at(10))
        }
        let snapshot = snapshot(of: days)
        #expect(snapshot.events == store.content.events)
        #expect(snapshot.days == [days])
    }

    @Test
    func `an event of a calendar that is not listed leads to a second look`() {
        let usual = store.content
        store.changes[3] = { $0.renumber() }
        store.changes[4] = { $0 = usual }
        #expect(snapshot(of: Self.week).events == usual.events)
        #expect(store.questions == 10)
    }

    @Test
    func `a calendar without events that gets another identifier is there under the new one`() {
        store.content.events = []
        store.changes[4] = { $0.renumber() }
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.calendars == store.content.calendars)
        #expect(snapshot.calendars.count == 1)
    }

    @Test
    func `an access that ends during the second look is told`() {
        store.changes[3] = { $0.renumber() }
        store.changes[8] = { $0.access = .denied }
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.access == .denied)
        #expect(snapshot.calendars.isEmpty)
        #expect(snapshot.events.isEmpty)
    }

    @Test
    func `a calendar that comes back during the second look is left out with its events`() {
        let club = DeviceCalendar(
            id: CalendarID("club"),
            description: CalendarDescription(title: "Club", account: "Home"),
        )
        store.content.calendars.insert(club, at: 0)
        store.content.add("Match", on: .monday, at(9)..<at(10))
        let whole = store.content
        store.changes[3] = { content in
            content.calendars = [club]
            content.events.removeAll { $0.calendar != club.id }
        }
        store.changes[8] = { $0 = whole }
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.calendars == [club])
        #expect(snapshot.events.map(\.title.text) == ["Match"])
    }
}
