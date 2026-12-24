import EventKit

extension EKEvent {
    /// Whether the user of the device has declined the invitation to the event.
    var isDeclined: Bool {
        // Most events have no invitees, and asking first saves loading them.
        guard hasAttendees, let attendees else { return false }
        return attendees.contains { $0.isCurrentUser && $0.participantStatus == .declined }
    }
}
