import Foundation
import HoursCore
import Testing

@Suite("A change while the calendars are read")
struct OneStateTests {
    /// What can happen to the calendars of a device.
    enum Change: CaseIterable {
        case accessEnds
        case calendarArrives
        case calendarGoes
        case calendarIsRenamed
        case identifiersChange
    }

    private static let days = [
        Period(.week, containing: .monday).days,
        Period(.week, containing: .monday).advanced(by: 2).days,
    ]
    private static let training = DeviceCalendar(
        id: CalendarID("training"),
        description: CalendarDescription(title: "Training", account: "Home"),
    )

    /// Returns a store with an event in each of both ranges.
    private static func store() -> ChangingStore {
        let store = ChangingStore()
        store.content.add("Review", on: .monday, at(9)..<at(10))
        store.content.add("Review", on: days[1].lowerBound, at(9)..<at(10))
        return store
    }

    private static func make(_ change: Change, in content: inout ChangingStore.Content) {
        switch change {
        case .accessEnds:
            // The list stays, which is the worst case: only the access tells why no event is left.
            content.access = .denied
            content.events = []
        case .calendarArrives:
            content.calendars.insert(training, at: 0)
            content.add("Run", on: .monday, at(18)..<at(19))
        case .calendarGoes:
            content.calendars = []
            content.events = []
        case .calendarIsRenamed:
            let id = ChangingStore.Content.office.id
            let name = CalendarDescription(title: "Office 2027", account: "Home")
            content.calendars = [DeviceCalendar(id: id, description: name)]
        case .identifiersChange:
            // A full sync also brings back what was gone.
            let whole = store().content
            content.calendars = whole.calendars
            content.events = whole.events
            content.renumber()
        }
    }

    private static func snapshot(in store: ChangingStore) -> Snapshot {
        let clock = DayClock(timeZone: .current)
        return Snapshot(of: days, clock: clock, at: clock.start(of: .monday), in: store)
    }

    /// Returns the actual hours of both ranges, nil where a cause stands instead.
    private static func hours(in store: ChangingStore) -> [Duration?] {
        var settings = SettingsDocument()
        settings.assign(.work, to: ChangingStore.Content.office.description, at: .now)
        let evaluation = Reading(snapshot(in: store), settings: settings).evaluation
        return days.map { days in
            evaluation?.summary(of: Period(.week, containing: days.lowerBound))?.actual
        }
    }

    @Test(arguments: Change.allCases)
    func `whenever it comes, all answers are those of before or all are those of after`(
        change: Change
    ) {
        let (before, after) = (Self.store(), Self.store())
        Self.make(change, in: &after.content)
        let states = [before, after].map(Self.snapshot)
        #expect(states[0] != states[1])
        let questions = before.questions
        for question in 1...questions + 1 {
            let store = Self.store()
            store.changes[question] = { Self.make(change, in: &$0) }
            #expect(states.contains(Self.snapshot(in: store)), "before question \(question)")
        }
    }

    @Test(arguments: Change.allCases, Change.allCases)
    func `whenever two of them come, both ranges have their hours or a cause`(
        first: Change,
        second: Change,
    ) {
        // Each of both looks puts six questions.
        for earlier in 1...12 {
            for later in earlier + 1...13 {
                let store = Self.store()
                store.changes[earlier] = { Self.make(first, in: &$0) }
                store.changes[later] = { Self.make(second, in: &$0) }
                let hours = Self.hours(in: store)
                #expect(
                    hours == [.hours(1), .hours(1)] || hours == [nil, nil],
                    "before questions \(earlier) and \(later)",
                )
            }
        }
    }
}
