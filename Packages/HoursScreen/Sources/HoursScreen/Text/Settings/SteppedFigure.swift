/// A figure between a button for less and one for more, such as “36 h”.
///
/// While a button is held, the figure runs on. The view then counts the steps and shows where they
/// lead to. Only when the finger lets go, the setting changes, once.
public struct SteppedFigure: Hashable, Sendable {
    /// The figure with its unit, such as “36 h”.
    public let text: String
    /// The sentence that VoiceOver speaks, such as “36 hours a week from July 2026”.
    public let spoken: String
    /// Sets what the figure shows.
    public let change: SettingsChange
    /// Goes one step down.
    public let less: ChangeButton
    /// Goes one step up.
    public let more: ChangeButton

    private let setting: Setting
    private let steps: Int

    /// Creates the figure of a setting.
    init(_ setting: Setting, steps: Int, _ formats: Formats) {
        self.setting = setting
        self.steps = steps
        let words = setting.words(steps, formats)
        text = words.text
        spoken = words.spoken
        change = setting.change(to: steps)
        let range = setting.range
        less = ChangeButton(
            title: Wording.Targets.less,
            change: steps > range.lowerBound ? setting.change(to: steps - 1) : nil,
        )
        more = ChangeButton(
            title: Wording.Targets.more,
            change: steps < range.upperBound ? setting.change(to: steps + 1) : nil,
        )
    }

    /// Returns the figure that a held button has reached after a number of steps, down for a
    /// negative number.
    ///
    /// The first steps are small and the following ones larger. At the end of what is allowed the
    /// figure stays.
    public func stepped(by count: Int, _ formats: Formats) -> Self {
        let reached = HeldSteps.value(from: steps, by: count, in: setting.range)
        return Self(setting, steps: reached, formats)
    }
}
