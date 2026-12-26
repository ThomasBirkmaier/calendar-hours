import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the work calendar, such as “Work is in Office”.
    static func work(_ context: SettingsContext) -> Self {
        calendars(.work, Wording.Settings.work, context)
    }

    /// Creates the sentence about the vacation calendar, such as “Days off are in Vacation”.
    static func vacation(_ context: SettingsContext) -> Self {
        calendars(.vacation, Wording.Settings.vacation, context)
    }

    /// Creates the sentence about the holidays, such as “plus 9 days from Holidays”.
    ///
    /// As long as nobody has said which of them are off, it asks for them in place of a number.
    static func holidays(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let (settings, facts) = (context.settings, context.facts)
        let calendars = word(for: .holidays, context, Words.spokenHolidays)
        let id = Place.Question.calendars(.holidays)
        guard settings.assignedCalendars.values.contains(.holidays) else {
            return Self(id: id, parts: [.text(Words.holidays), .word(calendars)])
        }
        // The days of a missing calendar are unknown, not none.
        let titles = calendars.isMissing ? nil : facts.titles(for: .holidays, by: settings).content
        let days =
            titles.map(TitleEvidence.daysOff)
            .map { SpokenText(context.formats.count($0, Wording.Days.counted)) }
            ?? SpokenText(text: Words.someDays, spoken: Words.spokenSomeDays)
        let isAsked = facts.asksForHolidays(by: settings)
        let word = Word(
            isAsked ? Words.openDays : days.text,
            .titles(.holidays),
            spoken: isAsked
                ? Words.spokenOpenDays(calendars.text)
                : Words.spokenDaysOff(days.spoken, calendars.text),
            context,
        )
        return Self(
            id: id,
            parts: [.text(Words.plus), .word(word), .text(Words.from), .word(calendars)],
        )
    }

    /// Creates the sentence about the commute calendars, such as “Commutes are in Commute”.
    ///
    /// Without one it says “Days on site are not counted”. It is a statement and no question,
    /// because nothing is missing for somebody who does not need them.
    static func commutes(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        guard context.settings.daysOnSite == nil else {
            return calendars(.commute, Words.commutes, context)
        }
        let id = Place.Question.calendars(.commute)
        let spoken = Words.spoken(Words.daysOnSite, Words.notCounted)
        var word = Word(Words.notCounted, id, spoken: spoken, context)
        word.isQuiet = true
        return Self(id: id, parts: [.text(Words.daysOnSite), .word(word)])
    }

    private static func calendars(
        _ role: CalendarRole,
        _ words: String,
        _ context: SettingsContext,
    ) -> Self {
        let word = word(for: role, context) { Wording.Settings.spoken(words, $0) }
        return Self(id: .calendars(role), parts: [.text(words), .word(word)])
    }

    /// Names the calendars with a role, whether this device has them or not.
    private static func word(
        for role: CalendarRole,
        _ context: SettingsContext,
        _ spoken: (String) -> String,
    ) -> Word {
        let settings = context.settings
        let calendars = context.facts.calendarNames(for: role, by: settings)
        let names =
            Word.short(calendars, Wording.Settings.both, context.formats)
            ?? Wording.Settings.noCalendar
        let missing = context.facts.missingCalendars(for: role, by: settings)
        return Word(
            names,
            .calendars(role),
            spoken: spoken(names),
            isMissing: !missing.isEmpty,
            context,
        )
    }
}
