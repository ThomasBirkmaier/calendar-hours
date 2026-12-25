/// The form of the date below a week, and how it stands there.
///
/// A Monday in the month before that of its week is written with its month, if this has room. In
/// a wide window it is as wide as its week. So it stands clear of the line of the month there, and
/// beside or in the glass only where it touches neither.
struct WeekDate {
    private typealias Label = Design.WideLabel

    /// The date in ever shorter forms.
    let texts: [String]
    /// How far right of the middle of its week it stands.
    let aside: Double
    /// Half of its width.
    let half: Double
    /// How much of it is seen, from 0 to 1, because one form goes before another one comes.
    let seen: Double

    /// Creates the date of a week.
    ///
    /// - Parameters:
    ///   - texts: All of its forms.
    ///   - way: How many weeks after the one at the cursor it stands.
    ///   - width: The width of a week at rest.
    ///   - wide: How far the strip has the form of a wide window, from 0 to 1.
    init(_ texts: [String], at way: Double, in width: Double, wide: Double) {
        let clear = max(Label.longDate + Label.besideLine - width.half, 0) * wide
        /// Returns whether the long form touches nothing where a week comes to rest.
        func hasRoom(_ way: Double) -> Bool {
            guard wide > 1.0.half else { return true }
            guard way != 0 else { return width >= Label.longDateFits }
            let glass = width.half + Design.Runner.besideWhenWide
            return abs(way * width + clear) - Label.longDate >= glass
        }
        let last = way.rounded(.down)
        let (before, after) = (hasRoom(last), hasRoom(last + 1))
        let isLong = texts.count > 1 && (way - last < 1.0.half ? before : after)
        self.texts = isLong ? texts : texts.suffix(1)
        aside = isLong ? clear * min(abs(way), 1) : 0
        half = isLong ? Label.longDate : Label.date
        seen = texts.count > 1 && before != after ? (way - last).turning : 1
    }
}
