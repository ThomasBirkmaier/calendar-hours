import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the sick titles, such as “and days called Sick”.
    static func sickness(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let names = names(.sickness, context)
        let spoken = names.map { Words.spoken(Words.spokenSickness, $0) }
        let word = word(.sickness, names, spoken ?? Words.spokenNoSickness, context)
        return Self(id: .titles(.sickness), parts: [.text(Words.sickness), word])
    }

    /// Creates the sentence about the commute titles, such as “On site when I see Bus or Train”.
    static func commute(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let names = names(.commute, context)
        let spoken = names.map { Words.spoken(Words.commute, $0) }
        let word = word(.commute, names, spoken ?? Words.spokenNoCommute, context)
        return Self(id: .titles(.commute), parts: [.text(Words.commute), word])
    }

    /// Returns the titles of a list as they stand in a sentence, or nil when there are none.
    private static func names(_ list: TitleList, _ context: SettingsContext) -> String? {
        let titles = context.settings.titles(in: list).map(\.name).sorted()
        return Word.short(titles, Wording.Settings.either, context.formats)
    }

    private static func word(
        _ list: TitleList,
        _ names: String?,
        _ spoken: String,
        _ context: SettingsContext,
    ) -> Part {
        .word(Word(names ?? Wording.Settings.noTitle, .titles(list), spoken: spoken, context))
    }
}
