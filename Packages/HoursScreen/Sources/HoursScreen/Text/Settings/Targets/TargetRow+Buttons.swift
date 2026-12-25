import HoursCore

extension TargetRow {
    /// What lets a target apply from another month, and what takes it away.
    public struct Buttons: Hashable, Sendable {
        /// Lets the target apply one month earlier.
        public let earlier: TapText
        /// Lets the target apply one month later.
        public let later: TapText
        /// Removes the target, so the one before it applies longer.
        public let removal: TapText

        /// Creates the buttons of a target at a place among all of them.
        init(at position: Int, in months: [Month], _ target: Duration, _ formats: Formats) {
            let start = months[position]
            let end = SettingsChange.target(TargetChange(target: nil, month: start))
            let move = { (count: Int) -> Tap? in
                let other = start.advanced(by: count)
                guard !months.contains(other) else { return nil }
                return .change(.all([end, .target(TargetChange(target: target, month: other))]))
            }
            earlier = TapText(Wording.Targets.earlier, move(-1))
            later = TapText(Wording.Targets.later, move(1))
            removal = TapText(
                Wording.Targets.remove(formats.dates.monthAndYear(start)),
                .change(end),
            )
        }
    }
}
