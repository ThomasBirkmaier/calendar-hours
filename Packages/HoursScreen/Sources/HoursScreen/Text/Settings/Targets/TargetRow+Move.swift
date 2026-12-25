import HoursCore

extension TargetRow {
    /// What lets a target apply from another month.
    public struct Move: Hashable, Sendable {
        /// Lets the target apply one month earlier.
        public let earlier: TapText
        /// Lets the target apply one month later.
        public let later: TapText

        /// Creates the ways of a target at a place among all of them.
        init(at position: Int, among targets: [(key: Month, value: Duration)]) {
            earlier = TapText(
                Wording.Targets.earlier,
                Self.move(position, by: -1, among: targets),
            )
            later = TapText(Wording.Targets.later, Self.move(position, by: 1, among: targets))
        }

        /// Returns what moves a target by a month, or nil when another one begins there.
        ///
        /// The earliest target gives way. It applies on all days before the next one, whatever its
        /// own month is, and nobody sees this month. So a change can begin in any past month.
        private static func move(
            _ position: Int,
            by months: Int,
            among targets: [(key: Month, value: Duration)],
        ) -> Tap? {
            let (start, target) = targets[position]
            let month = start.advanced(by: months)
            var changes = [TargetChange(target: nil, month: start)]
            if let other = targets.firstIndex(where: { $0.key == month }) {
                guard other == targets.startIndex else { return nil }
                changes.append(
                    TargetChange(target: targets[other].value, month: month.advanced(by: -1))
                )
            }
            changes.append(TargetChange(target: target, month: month))
            return .change(.all(changes.map(SettingsChange.target)))
        }
    }
}
