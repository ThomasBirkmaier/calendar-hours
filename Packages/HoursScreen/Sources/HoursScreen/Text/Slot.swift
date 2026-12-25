public import HoursCore

/// The place of a figure.
///
/// No figure is absent without a reason. Each slot has a reason of its own, because a missing
/// calendar withholds some figures and leaves others.
///
/// A slot holds neither what a tap does nor what VoiceOver speaks. A finger and a sentence take
/// several slots at once, such as the actual hours with the target hours, so both belong to what
/// holds the slots.
public enum Slot<Content: Sendable>: Sendable {
    /// The figure is known.
    case known(Content)
    /// There is no figure, and none is missing, like the target hours without a weekly target.
    case nothing
    /// The figure is on its way. What stood in its place before does not stay until then.
    case waiting
    /// The calendars leave the figure open.
    case withheld(Cause)

    /// The figure, or nil when it is absent.
    public var content: Content? {
        if case .known(let content) = self { content } else { nil }
    }

    /// Creates the slot of a figure that a cause, if there is one, can leave open.
    init(_ content: Content?, withheldBy cause: Cause?) {
        self = content.map(Self.known) ?? cause.map(Self.withheld) ?? .nothing
    }

    /// Returns the slot of what follows from the figure.
    ///
    /// A figure that is absent leaves what follows from it absent for the same reason.
    func flatMap<Next>(_ next: (Content) -> Slot<Next>) -> Slot<Next> {
        switch self {
        case .known(let content): next(content)
        case .nothing: .nothing
        case .waiting: .waiting
        case .withheld(let cause): .withheld(cause)
        }
    }

    /// Returns the slot of what is made from the figure.
    func map<Next>(_ next: (Content) -> Next) -> Slot<Next> {
        flatMap { .known(next($0)) }
    }

    /// Returns the slot of what is known as soon as it is certain whether there is a figure.
    func settled<Next>(_ next: () -> Next) -> Slot<Next> {
        switch self {
        case .known, .nothing: .known(next())
        case .waiting: .waiting
        case .withheld(let cause): .withheld(cause)
        }
    }

    /// Puts the figure into the words that VoiceOver speaks.
    ///
    /// - Parameters:
    ///   - words: Returns the words for the figure.
    ///   - nothing: The words when there is no figure and none is missing, if there are any.
    /// - Returns: The words, what is wrong when a cause withholds the figure, or nil as long as it
    ///   is on its way.
    func spoken(_ words: (Content) -> String, nothing: String?) -> String? {
        switch self {
        case .known(let content): words(content)
        case .nothing: nothing
        case .waiting: nil
        case .withheld(let cause): CauseText(cause).spoken
        }
    }
}

extension Slot where Content == String {
    /// What stands in the place of the figure: the figure, a dash when there is none, or nil as
    /// long as it is on its way or withheld.
    public var text: String? {
        switch self {
        case .known(let text): text
        case .nothing: Wording.noFigure
        case .waiting, .withheld: nil
        }
    }
}

extension Slot: Equatable where Content: Equatable {}

extension Slot: Hashable where Content: Hashable {}
