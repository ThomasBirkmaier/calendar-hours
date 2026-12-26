import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the other calendars, such as “6 of 9 other calendars shown”, or
    /// nil when there is nothing to choose from.
    ///
    /// It is the only one that changes no figure of the work.
    static func others(_ context: SettingsContext) -> Self? {
        typealias Words = Wording.Settings
        guard let text = shownOthers(context) else { return nil }
        let spoken = Words.spoken(text, Words.othersShown)
        var word = Word(text, .others, spoken: spoken, context)
        word.isQuiet = text == Words.noOthers
        return Self(id: .others, parts: [.word(word), .text(Words.othersShown)])
    }

    /// Returns how many of the calendars that the settings offer are shown, or nil without a
    /// choice.
    ///
    /// A single one leaves nothing to choose. The sentence stays as long as its question is open,
    /// so that it does not go from below a finger.
    private static func shownOthers(_ context: SettingsContext) -> String? {
        typealias Words = Wording.Settings
        let (settings, facts) = (context.settings, context.facts)
        guard let assignment = facts.assignment(by: settings).content,
            let offered = facts.offeredCalendars(in: assignment).content
        else { return unreadOthers(context) }
        let all = offered.count
        let shown = offered.count { !assignment.leftOut.contains($0.id) }
        let isOpen = context.question == .others && all > 0
        guard all > 1 || shown < all || isOpen else { return nil }
        guard shown > 0 else { return Words.noOthers }
        guard shown < all else { return Words.allOthers }
        let dates = context.formats.dates
        return Words.some(dates.number(shown), of: dates.number(all))
    }

    /// Returns what there is to say as long as nobody knows the calendars.
    private static func unreadOthers(_ context: SettingsContext) -> String? {
        typealias Words = Wording.Settings
        let settings = context.settings
        let leftOut = settings.leftOutCalendars.subtracting(settings.assignedCalendars.keys)
        guard leftOut.isEmpty else { return Words.someOthers }
        return context.question == .others ? Words.allOthers : nil
    }
}
