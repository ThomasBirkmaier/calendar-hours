/// What a colour stands for.
///
/// The colours themselves belong to the views, which have four of each: for a light and a dark
/// background, and both for more contrast.
public enum Tone: CaseIterable, Sendable {
    /// Figures and names, the target of the week that is read, and the cursor away from the present
    /// week.
    case ink
    /// Words, days off, targets and scales that stand back.
    case soft
    /// The fine line between things.
    case line
    /// The stronger fine line of frames and scales.
    case edge
    /// Days on site.
    case site
    /// Text on a day on site.
    case siteText
    /// Days on site that are not being read.
    case siteAway
    /// Text on a day on site that is not being read.
    case awayText
    /// Days at home.
    case home
    /// Days at home that are not being read.
    case homeAway
    /// The thin rest of a bar up to its target.
    case rail
    /// Now: the present week and what belongs to today, and nothing else.
    ///
    /// It comes and goes at once, never through another colour.
    case now
    /// The sheet below the glass.
    case pane
    /// No colour: such a mark takes away what lies behind it in the same drawing.
    case open
}
