import HoursCore

extension EventTitle {
    /// The text of the title as the calendar holds it, or what stands for an event without one.
    var name: String {
        text.allSatisfy(\.isWhitespace) ? Wording.Titles.noTitle : text
    }
}
