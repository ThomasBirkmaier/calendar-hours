import HoursCore

extension SettingsSentence {
    /// Creates the sentence about the weekly target of today, such as “36 h a week since July”.
    ///
    /// Before the first target applies, it tells of that one. A target that repeats the one before
    /// it changes nothing, so the sentence names the month with which these hours began.
    static func target(_ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        let (today, formats) = (context.facts.moment.today, context.formats)
        let targets = context.settings.weeklyTargets.byStartMonth.sorted { $0.key < $1.key }
        let begun = targets.prefix { $0.key <= today.month }
        guard let applying = begun.last ?? targets.first else {
            let word = Word(Words.noTarget, .targets, spoken: Words.noTarget, context)
            return Self(id: .targets, parts: [.word(word)])
        }
        let same = begun.reversed().prefix { $0.value == applying.value }
        let month = same.last?.key ?? applying.key
        let name =
            month.year == today.month.year ? month.name : formats.dates.monthAndYear(month)
        let span =
            if month > today.month {
                Words.from(name)
            } else if same.count < begun.count {
                Words.since(name)
            } else {
                Words.aWeek
            }
        let hours = formats.hours.hours(applying.value)
        let word = Word(
            Wording.Targets.hours(hours),
            .targets,
            spoken: Words.spoken(formats.spoken(hours: hours), span),
            context,
        )
        return Self(id: .targets, parts: [.word(word), .text(span)])
    }

    /// Creates the sentence about the on-site goal, such as “Goal on site is 60% a month”.
    ///
    /// Somebody who does not use days on site has no such sentence.
    static func goal(_ daysOnSite: DaysOnSite, _ context: SettingsContext) -> Self {
        typealias Words = Wording.Settings
        guard let goal = daysOnSite.goal else {
            let spoken = Words.spoken(Words.goal, Words.noGoal)
            let word = Word(Words.noGoal, .goal, spoken: spoken, context)
            return Self(id: .goal, parts: [.text(Words.goal), .word(word)])
        }
        let formats = context.formats
        let spoken = Wording.Targets.spokenGoal(formats.dates.number(goal.percent))
        let word = Word(
            formats.percent(goal.percent),
            .goal,
            spoken: Words.spoken(Words.goal, spoken),
            context,
        )
        return Self(id: .goal, parts: [.text(Words.goal), .word(word), .text(Words.aMonth)])
    }
}
