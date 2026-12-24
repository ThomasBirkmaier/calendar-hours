import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the sick titles, such as “and days called Sick”.
    static func sickness(_ settings: SettingsDocument, _ formats: Formats) -> Self {
        typealias Words = Wording.Settings
        return titles(.sickness, Words.sickness, Words.spokenSickness, settings, formats)
    }

    /// Creates the sentence about the commute titles, such as “On site when I see Bus or Train”.
    static func commute(_ settings: SettingsDocument, _ formats: Formats) -> Self {
        typealias Words = Wording.Settings
        return titles(.commute, Words.commute, Words.commute, settings, formats)
    }

    private static func titles(
        _ list: TitleList,
        _ words: String,
        _ spokenWords: String,
        _ settings: SettingsDocument,
        _ formats: Formats,
    ) -> Self {
        let titles = settings.titles(in: list).map(\.name).sorted()
        let names =
            Word.short(titles, Wording.Settings.either, formats) ?? Wording.Settings.nothing
        let spoken = Wording.Settings.spoken(spokenWords, names)
        return Self(parts: [.text(words), .word(Word(names, .titles(list), spoken: spoken))])
    }
}
