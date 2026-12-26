import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the sick titles, such as “and days called Sick”.
    static func sickness(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let titles = context.facts.titleNames(in: .sickness, by: context.settings)
        let names = Word.short(titles, Words.either, context.formats)
        let spoken = names.map { Words.spoken(Words.spokenSickness, $0) }
        let word = Word(
            names ?? Words.noTitle,
            .titles(.sickness),
            spoken: spoken ?? Words.spokenNoSickness,
            context,
        )
        return Self(id: .titles(.sickness), parts: [.text(Words.sickness), .word(word)])
    }
}
