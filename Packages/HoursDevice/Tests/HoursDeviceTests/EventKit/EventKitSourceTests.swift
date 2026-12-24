import EventKit
import HoursDevice
import Testing

@Suite("The calendars of this device", .timeLimit(.minutes(1)))
struct EventKitSourceTests {
    /// It asks for no event, so the calendars of the computer that runs the test stay untouched.
    @Test
    func `each report of the system arrives`() async {
        var changes = EventKitSource.shared.changes().makeAsyncIterator()
        #expect(await changes.next() != nil)
        for _ in 1...2 {
            NotificationCenter.default.post(name: .EKEventStoreChanged, object: nil)
            #expect(await changes.next() != nil)
        }
    }
}
