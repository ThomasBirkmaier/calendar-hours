import HoursCore

/// What VoiceOver comes to on the home screen, one element after the other.
///
/// Each figure is spoken with what it means. A cause is spoken once and not for every figure that
/// it withholds, and nothing is said about what is on its way. The strip, which names the week, is
/// an element of its own, `StripValue`.
public struct SpokenHome: Hashable, Sendable {
    /// What VoiceOver stops at.
    public struct Element: Hashable, Sendable {
        /// What it speaks.
        public let spoken: String
        /// What a tap does, or nil when there is nothing to tap.
        public let tap: Tap?
    }

    /// The elements in their order.
    public let elements: [Element]

    /// Creates the elements of a week.
    ///
    /// - Parameters:
    ///   - week: What the screen says about the week.
    ///   - open: What is open, or nil at rest.
    public init(_ week: WeekPage, open: Place.Open?) {
        let hours = Element(spoken: week.hours.spoken, tap: .step(week.hours.step))
        let share = Element(spoken: week.share.spoken, tap: .step(week.share.step))
        let difference = open == .hours(.week) ? week.difference.content : nil
        let figures = [
            week.hours.actual.hasAnswer ? hours : nil,
            difference.map { Element(spoken: $0.spoken, tap: nil) },
            week.share.percent.hasAnswer ? share : nil,
        ]
        elements = figures.compactMap(\.self) + (week.note.map(Self.elements) ?? [])
    }

    /// Returns the elements of what stands below the line of the week.
    private static func elements(of note: WeekPage.Note) -> [Element] {
        switch note {
        case .cause(let cause):
            [cause.title, cause.detail].compactMap(\.self).map { Element(spoken: $0, tap: nil) }
                + [Element(spoken: cause.button.spoken, tap: cause.button.tap)]
        case .daysOff(let days): days.map { Element(spoken: $0.spoken, tap: nil) }
        case .empty(let text): [Element(spoken: text, tap: nil)]
        }
    }
}
