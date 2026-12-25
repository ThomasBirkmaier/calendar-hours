import HoursScreen

/// Where the rows of the medium widget stand, in points of the widget that was drawn.
///
/// Without days on site the rows have the whole width, and the days of the week have their letters.
struct MediumPlaces: Equatable {
    /// Where one row stands.
    struct Row: Equatable {
        /// The foot of the texts.
        let foot: Double
        /// The middle of the line below them, or nil where a missing calendar leaves none.
        let line: Double?
    }

    /// The rows beside the days on site, each from the foot of its texts to the middle of its line,
    /// and the level hairlines between them.
    private enum Rates {
        static let week = 32.0...48
        static let month = 84.0...97
        static let year = 133.0...146
        static let upper = 63.5
        static let lower = 112.5
    }

    /// The same without days on site.
    private enum Hours {
        static let week = 30.0...50
        static let month = 91.0...104
        static let year = 137.0...150
        static let upper = 70.0
        static let lower = 116.0
    }

    /// What is different without days on site above a cause, where only the week has a line.
    private enum Note {
        static let year = 125.0
        static let lower = 104.0
        static let last = 138.0
        static let foot = 157.0
    }

    /// The rows beside the days on site, or beside a cause in their column.
    static let besideRates = Self(
        rows: [Row(Rates.week), Row(Rates.month), Row(Rates.year)],
        levels: [Rates.upper, Rates.lower],
        note: nil,
    )
    /// The rows alone, each with its line.
    static let alone = Self(
        rows: [Row(Hours.week), Row(Hours.month), Row(Hours.year)],
        levels: [Hours.upper, Hours.lower],
        note: nil,
    )
    /// The rows alone above the cause.
    static let aboveNote = Self(
        rows: [
            Row(Hours.week),
            Row(foot: Hours.month.lowerBound, line: nil),
            Row(foot: Note.year, line: nil),
        ],
        levels: [Hours.upper, Note.lower, Note.last],
        note: Note.foot,
    )

    /// The rows, from the top to the bottom.
    let rows: [Row]
    /// The level hairlines between them.
    let levels: [Double]
    /// The foot of the cause, or nil when it stands beside the hours.
    let note: Double?

    /// Whether the days on site or a cause stand beside the hours.
    var hasColumn: Bool { self == Self.besideRates }

    /// Returns the places for what a widget says.
    static func of(_ page: WidgetPage) -> Self {
        if page.rows.contains(where: { $0.onSite != nil }) { return besideRates }
        return page.note == nil ? alone : aboveNote
    }
}

extension MediumPlaces.Row {
    /// Creates a row from the foot of its texts to the middle of its line.
    init(_ place: ClosedRange<Double>) {
        self.init(foot: place.lowerBound, line: place.upperBound)
    }
}
