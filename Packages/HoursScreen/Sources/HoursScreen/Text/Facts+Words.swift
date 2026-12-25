import HoursCore

extension Facts {
    /// What stands for a day without an event, which names a commute only when there can be one and
    /// no calendar of commutes is missing.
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

    /// Returns what stands for a period without a recorded day.
    ///
    /// As long as the period has not ended, a day can still come.
    func noDays(in period: Period) -> String {
        period.days.upperBound < moment.today ? Wording.Days.noRecordedDays : Wording.Days.noDaysYet
    }
}
