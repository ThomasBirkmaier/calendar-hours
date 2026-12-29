import HoursScreen

/// The measures and the tones of the line of a week in a widget, in points.
struct WeekLook {
    /// What is written in the days.
    enum Words {
        /// The letter of the weekday, as far as it has room.
        case letters
        /// The letter and below it the hours.
        case hours
    }

    /// The days without any words.
    static let plain = Self(words: nil)
    /// The days with their letters.
    static let letters = Self(words: .letters)
    /// Lower days with their letters, between two lines of text.
    static let low = Self(
        words: .letters,
        letter: WidgetDesign.Day.lowLetter,
        letterFoot: WidgetDesign.Day.lowLetterFoot,
    )
    /// The days on the glass of the large widget.
    static let glass = Self(
        words: .hours,
        corner: LargeDesign.Day.corner,
        air: LargeDesign.Day.air,
        notch: LargeDesign.Day.notch,
    )
    /// The days in the list below it, which step back behind those on the glass.
    static let list = Self(
        words: nil,
        start: LargeDesign.List.start,
        site: .siteAway,
        home: .homeAway,
        target: .soft,
    )

    /// What is written in the days, or nil.
    let words: Words?
    /// How large a letter is that stands alone, and how far its foot is below the middle.
    var letter = WidgetDesign.Day.letter
    var letterFoot = WidgetDesign.Day.letterFoot
    /// How round the corners of a day are.
    var corner = WidgetDesign.Day.corner
    /// What stays free at both sides of a day.
    var air = WidgetDesign.Day.air
    /// The notches begin this far outside the days.
    var start = WidgetDesign.Day.start
    /// How long they are.
    var notch = WidgetDesign.Day.notch
    /// The tone of the days on site, of those at home, and of the notches at the target.
    var site = Tone.site
    var home = Tone.home
    var target = Tone.ink
}
