import HoursCore

extension Facts {
    /// What stands for a day without an event, which names a commute only when there can be one and
    /// no commute calendar is missing.
    var noWork: String {
        knowsCommutes ? Wording.Days.noWorkAndNoCommute : Wording.Days.noWork
    }

    /// The same in ever shorter forms, for a row with little room.
    var shorterNoWork: [String] {
        knowsCommutes ? [noWork, Wording.Days.noEvents] : [noWork]
    }

    private var knowsCommutes: Bool { countsDaysOnSite && knows(.timeWithCommute) }

    /// Returns how a period is named today.
    func name(of period: Period, _ formats: Formats) -> PeriodName {
        PeriodName(period, today: moment.today, format: formats.dates)
    }

    /// Returns how VoiceOver names a week of a month or a month of a year.
    ///
    /// Of a week that reaches into another month only the days in this one count, so only they are
    /// named.
    func spokenName(of part: Period, in period: Period, _ formats: Formats) -> String {
        let (name, dates) = (name(of: part, formats), formats.dates)
        let days = part.days.clamped(to: period.days)
        guard days != part.days else { return name.spoken }
        let spoken = days.count == 1 ? dates.spoken(days.lowerBound) : dates.spoken(days)
        return Wording.joined([name.title, spoken])
    }

    /// Returns what stands for a period without a recorded day.
    ///
    /// As long as the period has not ended, a day can still come.
    func noDays(in period: Period) -> String {
        period.days.upperBound < moment.today ? Wording.Days.noRecordedDays : Wording.Days.noDaysYet
    }
}
