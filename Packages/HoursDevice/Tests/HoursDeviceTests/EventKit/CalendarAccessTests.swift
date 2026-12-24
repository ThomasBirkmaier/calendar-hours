import EventKit
import HoursCore
import Testing

@testable import HoursDevice

@Suite("What the system says about the calendar access")
struct CalendarAccessTests {
    @Test(arguments: [
        (EKAuthorizationStatus.fullAccess, CalendarAccess.granted),
        (.notDetermined, .undecided),
        (.denied, .denied),
        (.restricted, .denied),
    ])
    func `only write-only access depends on an earlier question`(
        status: EKAuthorizationStatus,
        access: CalendarAccess,
    ) {
        #expect(CalendarAccess(status, isRefused: false) == access)
        #expect(CalendarAccess(status, isRefused: true) == access)
    }

    @Test
    func `write-only access is undecided until the system has asked for more`() {
        #expect(CalendarAccess(.writeOnly, isRefused: false) == .undecided)
        #expect(CalendarAccess(.writeOnly, isRefused: true) == .denied)
    }
}
