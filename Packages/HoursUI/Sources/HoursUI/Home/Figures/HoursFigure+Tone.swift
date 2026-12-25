import HoursScreen

extension HoursFigure {
    /// The tone of the actual hours, which step back when nobody worked and when a word or a dash
    /// stands in their place.
    var tone: Tone { isZero || actual.content == nil ? .soft : .ink }
}
