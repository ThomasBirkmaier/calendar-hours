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
            let id = content.calendars[0].id
            let name = CalendarDescription(title: "Office 2027", account: "Home")
            content.calendars = [DeviceCalendar(id: id, description: name)]
        case .identifiersChange:
            content.renumber()
        }
    }

    private static func snapshot(in store: ChangingStore) -> Snapshot {
        let clock = DayClock(timeZone: .current)
        return Snapshot(of: days, clock: clock, at: clock.start(of: .monday), in: store)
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
}
