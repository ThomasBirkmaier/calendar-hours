import HoursCore

extension WeekPage {
    /// Reasons for days off side by side.
    public struct DaysOffLine: Hashable, Sendable {
        /// The reasons that the line names, from Monday on.
        public let daysOff: [DaysOff]
        /// How many reasons it leaves out, such as “+2”, which opens the days of the week, or nil
        /// when it names each one.
        public let rest: TapText?

        /// Returns the lines from the one with all reasons to the one with the first alone.
        static func all(_ reasons: [DaysOff], _ formats: Formats) -> [Self] {
            (1...reasons.count).reversed()
                .map { count in
                    let left = reasons.count - count
                    let others = TapText(
                        text: Wording.more(formats.dates.number(left)),
                        spoken: formats.count(left, Wording.Week.moreReasons),
                        tap: .step(.tap(.hours(.week))),
                    )
                    return Self(
                        daysOff: Array(reasons.prefix(count)),
                        rest: left > 0 ? others : nil,
                    )
                }
        }
    }
}
