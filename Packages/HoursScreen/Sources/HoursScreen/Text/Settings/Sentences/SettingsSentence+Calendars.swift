import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the work calendar, such as “Work is in Office”.
    static func work(_ settings: SettingsDocument, _ facts: Facts, _ formats: Formats) -> Self {
        calendars(.work, Wording.Settings.work, settings, facts, formats)
    }

    /// Creates the sentence about the vacation calendar, such as “Days off are in Vacation”.
    static func vacation(
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Self {
        calendars(.vacation, Wording.Settings.vacation, settings, facts, formats)
    }

    /// Creates the sentence about the holidays, such as “plus 9 days from Holidays”.
    static func holidays(
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Self {
        typealias Words = Wording.Settings
        let calendars = word(for: .holidays, settings, facts, formats, Words.spokenHolidays)
        guard settings.assignedCalendars.values.contains(.holidays) else {
            return Self(parts: [.text(Words.holidays), .word(calendars)])
        }
        // The days of a missing calendar are unknown, not none.
        let titles = calendars.isMissing ? nil : facts.titles(for: .holidays, by: settings).content
        let days =
            switch titles.map(TitleEvidence.daysOff) {
            case nil: SpokenText(text: Words.someDays, spoken: Words.spokenSomeDays)
            case 0: SpokenText(text: Words.noDays, spoken: Words.spokenNoDays)
            case let count?: SpokenText(formats.count(count, Words.days))
            }
        let spoken = Words.spokenDaysOff(days.spoken, calendars.text)
        let word = Word(days.text, .titles(.holidays), spoken: spoken)
        return Self(
            parts: [.text(Words.plus), .word(word), .text(Words.from), .word(calendars)]
        )
    }

    private static func calendars(
        _ role: CalendarRole,
        _ words: String,
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
    ) -> Self {
        let word = word(for: role, settings, facts, formats) { Wording.Settings.spoken(words, $0) }
        return Self(parts: [.text(words), .word(word)])
    }

    /// Names the calendars with a role, whether this device has them or not.
    private static func word(
        for role: CalendarRole,
        _ settings: SettingsDocument,
        _ facts: Facts,
        _ formats: Formats,
        _ spoken: (String) -> String,
    ) -> Word {
        let calendars = settings.assignedCalendars.filter { $0.value == role }.keys
        let names =
            Word.short(calendars.names, Wording.Settings.both, formats)
            ?? Wording.Settings.noCalendar
        let isMissing = !facts.missingCalendars(for: role, by: settings).isEmpty
        return Word(names, .calendars(role), spoken: spoken(names), isMissing: isMissing)
    }
}
