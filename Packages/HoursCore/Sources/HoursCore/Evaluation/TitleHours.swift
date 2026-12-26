/// The hours of a title in a period, with the events that they are made of.
public struct TitleHours: Hashable, Sendable {
    /// The title, the first by its text where the events of the period spell it differently.
    public let title: EventTitle
    /// The time within the period that at least one of the events covers.
    public let hours: Duration
    /// The events that touch the period, each one once and the earliest one first.
    ///
    /// They have their whole times, also where these reach beyond the period.
    public let events: [CountedEvent]
    /// What the title means when it is compared with another one.
    let meaning: TitleMeaning
}

extension Sequence<TitleHours> {
    /// Returns the hours of a title, however it is written, or nil when it is none of these.
    ///
    /// It reads only this title anew, so a page can look through hundreds of them in each frame.
    public func first(with title: EventTitle) -> TitleHours? {
        let meaning = title.meaning
        return first { $0.meaning == meaning }
    }
}
