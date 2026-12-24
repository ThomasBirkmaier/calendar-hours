import EventKit
import HoursCore
import Testing

@testable import HoursDevice

@Suite("Leave out declined invitations")
struct InvitationTests {
    private let calendars = DraftCalendars()

    /// Returns the actual hours of a week whose only event is an invitation in the work calendar on
    /// Monday from 09:00 to 10:00.
    private func hours(_ replies: Guest.Reply...) throws -> String? {
        let invitation = Invitation.make(from: calendars.event("Review"))
        return try Invitation.with(replies) { try calendars.week(of: [invitation]).actual }
    }

    @Test
    func `[SR-d6056e19299d/AK-zt4t] a declined invitation holds no hours`() throws {
        #expect(try hours(.user(.declined)) == "0.0")
        #expect(try hours(.other(.accepted), .user(.declined)) == "0.0")
        #expect(try hours(.user(.declined), .other(.accepted)) == "0.0")
    }

    @Test
    func `[SR-d6056e19299d/AK-xmcn] an invitation without an answer counts`() throws {
        #expect(try hours(.user(.pending)) == "1.0")
    }

    @Test
    func `[SR-d6056e19299d/AK-w0tr] an invitation answered with maybe counts`() throws {
        #expect(try hours(.user(.tentative)) == "1.0")
    }

    @Test
    func `the answer of another person does not matter`() throws {
        #expect(try hours(.other(.declined)) == "1.0")
        #expect(try hours(.other(.declined), .user(.accepted)) == "1.0")
        #expect(try hours(.user(.accepted), .other(.declined)) == "1.0")
    }
}
