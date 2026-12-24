import HoursDevice
import Testing

@testable import HoursUI

@Suite("What the app says about the calendar access")
struct CalendarAccessTextTests {
    @Test
    func `each state has a text of its own`() {
        let texts = [CalendarAccess.undecided, .granted, .denied].map(\.text)
        #expect(Set(texts).count == texts.count)
        #expect(!texts.contains(""))
    }
}
