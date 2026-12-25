import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the sick titles, such as “and days called Sick”.
    static func sickness(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let names = names(.sickness, context)
        let spoken = names.map { Words.spoken(Words.spokenSickness, $0) }
        let word = Word(
            names ?? Words.noTitle,
            .titles(.sickness),
            spoken: spoken ?? Words.spokenNoSickness,
            context,
        )
        return Self(id: .titles(.sickness), parts: [.text(Words.sickness), .word(word)])
    }

    /// Creates the sentence about the commute titles, such as “On site when I see Bus or Train”.
    ///
    /// Without one it says “Days on site are not counted”. It is a statement and no question,
    /// because nothing is missing for somebody who does not need them.
    static func commute(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let names = names(.commute, context)
        let words = names == nil ? Words.daysOnSite : Words.commute
        let text = names ?? Words.notCounted
        var word = Word(text, .titles(.commute), spoken: Words.spoken(words, text), context)
        word.isQuiet = names == nil
        return Self(id: .titles(.commute), parts: [.text(words), .word(word)])
    }

    /// Returns the titles of a list as they stand in a sentence, or nil when there are none.
    private static func names(_ list: TitleList, _ context: SettingsContext) -> String? {
        let titles = context.facts.titleNames(in: list, by: context.settings)
        return Word.short(titles, Wording.Settings.either, context.formats)
    }
}
