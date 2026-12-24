import EventKit
import ObjectiveC

/// An event with an invitee, which only the server of a calendar can make otherwise.
///
/// EventKit creates its objects itself, so an event becomes an invitation by a change of its class.
final class Invitation: EKEvent {
    override var hasAttendees: Bool { true }
    override var attendees: [EKParticipant] {
        [class_createInstance(Guest.self, 0)].compactMap { $0 as? EKParticipant }
    }

    /// Makes an event an invitation with one invitee, a `Guest`.
    static func make(from event: EKEvent) -> EKEvent {
        object_setClass(event, Self.self)
        return event
    }

    deinit {
        // Nothing has to be given back.
    }
}
