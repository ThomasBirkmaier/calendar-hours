import Foundation
import HoursCore

/// Why a day is off, such as “Whit Monday”.
public struct DayOffText: Hashable, Sendable {
    /// The title of the event that gives the reason, such as “Whit Monday”.
    public let title: String
    /// The kind of the reason, such as “Holiday”, or nil when the title already says it.
    public let kind: String?

    /// What VoiceOver speaks behind a date.
    var spoken: String {
        kind.map { Wording.DaysOff.spoken($0, title) } ?? title
    }

    /// Creates the text for a reason.
    ///
    /// An event without a title leaves the kind of the reason.
    init(_ dayOff: DayOff) {
        let name = dayOff.reason.name
        let text = dayOff.title.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let saysKind = text.isEmpty || text.caseInsensitiveCompare(name) == .orderedSame
        title = text.isEmpty ? name : text
        kind = saysKind ? nil : name
    }
}
