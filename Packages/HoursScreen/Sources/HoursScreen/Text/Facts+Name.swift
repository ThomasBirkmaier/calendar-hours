import HoursCore

extension Facts {
    /// Returns how a period is named today.
    func name(of period: Period, _ formats: Formats) -> PeriodName {
        PeriodName(period, today: moment.today, format: formats.dates)
    }
}
