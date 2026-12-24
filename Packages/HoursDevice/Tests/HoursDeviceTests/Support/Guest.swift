import EventKit
import ObjectiveC

/// An invitee of an `Invitation`.
///
/// EventKit has no way to create one. An object that nothing has initialised holds only zeros, and
/// zeros are a valid reply.
final class Guest: EKParticipant {
    /// Who the invitee is and what they have answered.
    struct Reply {
        let isUser: Bool
        let answer: EKParticipantStatus

        static func user(_ answer: EKParticipantStatus) -> Self {
            Self(isUser: true, answer: answer)
        }

        static func other(_ answer: EKParticipantStatus) -> Self {
            Self(isUser: false, answer: answer)
        }
    }

    private var reply = Reply.other(.unknown)

    override var isCurrentUser: Bool { reply.isUser }
    override var participantStatus: EKParticipantStatus { reply.answer }

    static func make(_ reply: Reply) -> EKParticipant? {
        let guest = class_createInstance(Self.self, 0) as? Self
        guest?.reply = reply
        return guest
    }

    deinit {
        // Nothing has to be given back.
    }
}
