import EventKit
import HoursDevice
import Testing

@Suite("The calendars of this device", .timeLimit(.minutes(1)))
struct EventKitSourceTests {
    /// It asks for no event, so the calendars of the computer that runs the test stay untouched.
    @Test
    func `a report of the system arrives`() async {
        var changes = EventKitSource.shared.changes().makeAsyncIterator()
        #expect(await changes.next() != nil)
        NotificationCenter.default.post(name: .EKEventStoreChanged, object: nil)
        #expect(await changes.next() != nil)
    }
}
