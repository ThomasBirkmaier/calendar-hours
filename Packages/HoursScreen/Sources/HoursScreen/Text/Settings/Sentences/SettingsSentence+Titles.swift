import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the sick titles, such as “and days called Sick”.
    static func sickness(_ settings: SettingsDocument, _ formats: Formats) -> Self {
        typealias Words = Wording.Settings
        let names = names(.sickness, settings, formats)
        let spoken = names.map { Words.spoken(Words.spokenSickness, $0) }
        return Self(
            parts: [
                .text(Words.sickness),
                word(.sickness, names, spoken ?? Words.spokenNoSickness),
            ]
        )
    }

    /// Creates the sentence about the commute titles, such as “On site when I see Bus or Train”.
    static func commute(_ settings: SettingsDocument, _ formats: Formats) -> Self {
        typealias Words = Wording.Settings
        let names = names(.commute, settings, formats)
        let spoken = names.map { Words.spoken(Words.commute, $0) }
        return Self(
            parts: [
                .text(Words.commute), word(.commute, names, spoken ?? Words.spokenNoCommute),
            ]
        )
    }

    /// Returns the titles of a list as they stand in a sentence, or nil when there are none.
    private static func names(
        _ list: TitleList,
        _ settings: SettingsDocument,
        _ formats: Formats,
    ) -> String? {
        let titles = settings.titles(in: list).map(\.name).sorted()
        return Word.short(titles, Wording.Settings.either, formats)
    }

    private static func word(_ list: TitleList, _ names: String?, _ spoken: String) -> Part {
        .word(Word(names ?? Wording.Settings.noTitle, .titles(list), spoken: spoken))
    }
}
