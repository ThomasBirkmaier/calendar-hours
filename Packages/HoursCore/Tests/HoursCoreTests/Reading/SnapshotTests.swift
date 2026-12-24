import Foundation
import HoursCore
import Testing

@Suite("Access, calendars and events of one moment")
struct SnapshotTests {
    private static let week = Period(.week, containing: .monday).days

    private let store = ChangingStore()
    private let clock = DayClock(timeZone: .current)

    private func snapshot(of days: ClosedRange<Day>...) -> Snapshot {
        Snapshot(of: days, clock: clock, at: clock.start(of: .wednesday), in: store)
    }

    @Test
    func `a snapshot tells what it was asked for and what the store holds`() {
        store.add("Review", on: .monday, at(9)..<at(10))
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.time == clock.start(of: .wednesday))
        #expect(snapshot.clock == clock)
        #expect(snapshot.days == [Self.week])
        #expect(snapshot.access == .granted)
        #expect(snapshot.calendars == [ChangingStore.office])
        #expect(snapshot.events == store.events)
        #expect(store.asked == [Self.week])
    }

    @Test(arguments: [CalendarAccess.undecided, .denied])
    func `without access nothing is asked, as that could already ask the user`(
        access: CalendarAccess
    ) {
        store.accesses = [access]
        store.add("Review", on: .monday, at(9)..<at(10))
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.access == access)
        #expect(snapshot.calendars.isEmpty)
        #expect(snapshot.events.isEmpty)
        #expect(store.asked.isEmpty)
    }

    @Test(arguments: [
        [CalendarAccess.granted, .denied],
        [.granted, .denied, .granted, .denied],
    ])
    func `an access that ends during the look leaves neither calendars nor events`(
        accesses: [CalendarAccess]
    ) {
        store.accesses = accesses
        store.add("Review", on: .monday, at(9)..<at(10))
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.access == .denied)
        #expect(snapshot.calendars.isEmpty)
        #expect(snapshot.events.isEmpty)
    }

    @Test
    func `an access that is back after the look leads to a second look`() {
        store.accesses = [.granted, .denied, .granted]
        store.add("Review", on: .monday, at(9)..<at(10))
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.access == .granted)
        #expect(snapshot.events == store.events)
        #expect(store.asked.count == 2)
    }

    @Test
    func `a calendar that changes its identifier during the look is looked at once more`() {
        store.add("Review", on: .monday, at(9)..<at(10))
        store.steps = [{ $0.renumber() }]
        let snapshot = snapshot(of: Self.week)
        #expect(snapshot.calendars.map(\.id) == [CalendarID("office+")])
        #expect(snapshot.events.map(\.calendar) == [CalendarID("office+")])
        #expect(store.asked.count == 2)
    }

    @Test
    func `a second change during the second look leaves no event without its calendar`() {
        let club = DeviceCalendar(
            id: CalendarID("club"),
            description: CalendarDescription(title: "Club", account: "Home"),
        )
        store.add("Review", on: .monday, at(9)..<at(10))
        store.calendars.insert(club, at: 0)
        store.add("Match", on: .monday, at(9)..<at(10))
        store.steps = [{ $0.renumber() }, { $0.renumber() }]
        let snapshot = snapshot(of: Self.week)
        #expect(
            snapshot.calendars.map(\.id.rawValue) == ["club+", "office+", "club++", "office++"]
        )
        #expect(
            snapshot.calendars.map(\.description.title) == ["Club", "Office", "Club", "Office"]
        )
        #expect(snapshot.events.map(\.calendar.rawValue) == ["office++", "club++"])
        #expect(store.asked.count == 2)
    }

    @Test
    func `an event that touches several of the ranges is there once`() {
        store.add("Release", on: .tuesday, at(22)..<at(26))
        store.add("Audit", on: .monday, at(9)..<at(24 * 4 + 9))
        store.add("Trade fair", at: .allDay(.wednesday ... .friday))
        let snapshot = snapshot(
            of: .monday ... .tuesday,
            .wednesday ... .wednesday,
            .friday ... .saturday,
        )
        #expect(snapshot.events.map(\.title.text) == ["Release", "Audit", "Trade fair"])
    }

    @Test
    func `an event at the border of two ranges belongs to the day it starts on`() {
        store.add("Late shift", on: .tuesday, at(22)..<at(24))
        store.add("Early shift", on: .wednesday, at(0)..<at(6))
        store.add("Call", on: .thursday, at(0)..<at(0))
        let snapshot = snapshot(of: .monday ... .tuesday, .wednesday ... .wednesday)
        #expect(snapshot.events.map(\.title.text) == ["Late shift", "Early shift"])
    }
}
