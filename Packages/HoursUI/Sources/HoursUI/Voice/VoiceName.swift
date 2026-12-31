import HoursScreen

/// What tells an element of VoiceOver from all others, whatever opens or closes before it.
///
/// By its place alone, VoiceOver would stay where it is and find another figure there.
struct VoiceName: Hashable {
    /// What it tells of, or the last figure before it, or nil behind something else.
    let subject: SpokenHome.Element.Subject?
    /// Where nothing says what it tells of, what a tap does on it, or on the last one before it
    /// that can be tapped.
    let tap: Tap?
    /// Its number among those that follow the same element.
    private(set) var number = 0

    /// Creates the first name for what an element tells of.
    init(subject: SpokenHome.Element.Subject?, tap: Tap?) {
        self.subject = subject
        self.tap = subject == nil ? tap : nil
    }

    /// Creates the first name of an element, or nil when it belongs to the one before it.
    init?(of element: SpokenHome.Element) {
        guard element.subject != nil || element.tap != nil else { return nil }
        self.init(subject: element.subject, tap: element.tap)
    }

    /// Returns the name with another number.
    func numbered(_ number: Int) -> Self {
        var name = self
        name.number = number
        return name
    }

    /// Returns where VoiceOver goes on when nothing has this name any more.
    ///
    /// From days on site that are gone, it goes to the hours of the same period, and from the other
    /// calendars or what closes them to the first of what stands in their place.
    ///
    /// - Parameter names: All names that there are now.
    /// - Returns: One of them, or nil as long as this one is there and when VoiceOver itself
    ///   finds the next place.
    func next(in names: [Self]) -> Self? {
        guard !names.contains(self) else { return nil }
        if case .onSite(let unit) = subject { return names.first { $0.subject == .hours(unit) } }
        return tap?.isOfOthers == true ? names.first { $0.tap?.isOfOthers == true } : nil
    }
}
