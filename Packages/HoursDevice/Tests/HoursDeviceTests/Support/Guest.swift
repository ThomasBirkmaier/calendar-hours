import EventKit

/// The invitee of an `Invitation`.
final class Guest: EKParticipant {
    /// Who the invitee is and what they have answered.
    struct Reply {
        let isUser: Bool
        let answer: EKParticipantStatus
    }

    private static let current = TaskLocal(wrappedValue: Reply(isUser: true, answer: .unknown))

    override var isCurrentUser: Bool { Self.current.get().isUser }
    override var participantStatus: EKParticipantStatus { Self.current.get().answer }

    /// Lets every invitee have a reply while the operation runs.
    static func with<Result>(_ reply: Reply, _ operation: () throws -> Result) rethrows -> Result {
        try current.withValue(reply, operation: operation)
    }

    deinit {
        // Nothing has to be given back.
    }
}
