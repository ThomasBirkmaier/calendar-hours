extension SpokenHome {
    /// What VoiceOver stops at.
    public struct Element: Hashable, Sendable {
        /// What it speaks.
        public let spoken: String
        /// What a tap does, or nil when there is nothing to tap.
        public let tap: Tap?
    }
}

extension SpokenHome.Element {
    /// Creates words with nothing to tap.
    init(_ spoken: String) {
        self.init(spoken: spoken, tap: nil)
    }

    /// Creates a figure or a day whose tap does a step.
    init(_ spoken: String, _ step: Step) {
        self.init(spoken: spoken, tap: .step(step))
    }

    /// Creates words that can be tapped.
    init(_ button: TapText) {
        self.init(spoken: button.spoken, tap: button.tap)
    }

    /// Creates the hours of a period, or nil when nothing can be said about them.
    init?(_ hours: HoursFigure) {
        guard hours.actual.hasAnswer else { return nil }
        self.init(hours.spoken, hours.step)
    }

    /// Creates the attendance rate of a period, or nil when nothing can be said about it.
    init?(_ share: ShareFigure) {
        guard share.percent.hasAnswer else { return nil }
        self.init(share.spoken, share.step)
    }

    /// Creates the days that a rate is made of, or nil when no rate is open.
    init?(_ split: ShareSplit, beside open: Breakdown?) {
        guard case .attendance = open, split.text.hasAnswer else { return nil }
        self.init(split.spoken)
    }
}
