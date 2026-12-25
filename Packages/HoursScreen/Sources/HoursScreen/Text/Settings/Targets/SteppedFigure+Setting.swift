import HoursCore

extension SteppedFigure {
    /// What a figure sets, and how it counts its steps.
    enum Setting: Hashable {
        /// The weekly target from a month on, in steps of a tenth of an hour.
        case target(from: Month)
        /// The on-site goal, in steps of one percent.
        case goal

        private static let roundGoal = 5

        /// The number of steps from one round figure to the next, to which a held button goes: a
        /// whole hour, or five percent.
        var round: Int {
            switch self {
            case .target: Self.steps(in: .hours(1))
            case .goal: Self.roundGoal
            }
        }

        /// The numbers of steps that are allowed.
        var range: ClosedRange<Int> {
            switch self {
            case .target:
                Self.steps(
                    in: WeeklyTargets.range.lowerBound
                )...Self.steps(in: WeeklyTargets.range.upperBound)
            case .goal: OnSiteGoal.allowed
            }
        }

        /// Returns the number of steps in a weekly target.
        static func steps(in target: Duration) -> Int {
            Int((target / WeeklyTargets.step).rounded())
        }

        /// Returns the figure with its unit and the sentence that VoiceOver speaks.
        func words(_ steps: Int, _ formats: Formats) -> SpokenText {
            switch self {
            case .target(let month):
                let hours = formats.hours.hours(WeeklyTargets.step * steps)
                return SpokenText(
                    text: Wording.Targets.hours(hours),
                    spoken: Wording.Targets.spokenTarget(
                        formats.spoken(hours: hours),
                        formats.dates.monthAndYear(month),
                    ),
                )
            case .goal:
                let percent = formats.dates.number(steps)
                return SpokenText(
                    text: Wording.Rate.percent(percent),
                    spoken: Wording.Targets.spokenGoal(percent),
                )
            }
        }

        /// Returns the change that sets the figure.
        func change(to steps: Int) -> SettingsChange {
            switch self {
            case .target(let month):
                .target(TargetChange(target: WeeklyTargets.step * steps, month: month))
            case .goal: .goal(OnSiteGoal(percent: steps))
            }
        }
    }
}
