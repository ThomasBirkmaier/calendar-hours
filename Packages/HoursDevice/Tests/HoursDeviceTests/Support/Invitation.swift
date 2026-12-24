import EventKit
import ObjectiveC

/// An event with invitees, which only the server of a calendar can make otherwise.
///
/// EventKit creates its objects itself, so an event becomes an invitation by a change of its class.
final class Invitation: EKEvent {
    private static let replies = TaskLocal<[Guest.Reply]>(wrappedValue: [])

    override var hasAttendees: Bool { true }
    override var attendees: [EKParticipant] { Self.replies.get().compactMap(Guest.make) }

    /// Makes an event an invitation.
    static func make(from event: EKEvent) -> EKEvent {
        object_setClass(event, Self.self)
        return event
    }

    /// Lets every invitation have invitees with these replies while the operation runs.
    static func with<Result>(
        _ guests: [Guest.Reply],
        _ operation: () throws -> Result,
    ) rethrows -> Result {
        try replies.withValue(guests, operation: operation)
    }

    deinit {
        // Nothing has to be given back.
    }
}
