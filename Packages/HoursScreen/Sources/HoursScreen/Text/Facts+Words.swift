import HoursCore

extension Facts {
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
