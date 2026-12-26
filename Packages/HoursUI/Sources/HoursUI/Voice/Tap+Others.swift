import HoursScreen

extension Tap {
    /// Whether it opens or closes an other calendar, the titles of work or the list of calendars.
    var isOfOthers: Bool {
        if case .step(.tap(let open)) = self { open.isOfOthers } else { false }
    }

    /// Whether it opens or closes the events of a day.
    var isOfDay: Bool { if case .step(.day) = self { true } else { false } }

    /// Whether it reads the next event of a day.
    var isOfNextEvent: Bool { if case .step(.nextEvent) = self { true } else { false } }

    /// Whether it opens or closes the titles of an other calendar or of the work.
    var isOfTitles: Bool {
        switch self {
        case .step(.tap(.other)), .step(.tap(.work)): true
        default: false
        }
    }

    /// Whether it opens or closes the events of a title.
    var isOfTitle: Bool { if case .step(.title) = self { true } else { false } }
}
