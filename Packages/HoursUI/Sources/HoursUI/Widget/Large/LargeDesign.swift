import HoursScreen
import SwiftUI

/// The sizes and places of the large widget, in points of the widget that was drawn.
enum LargeDesign {
    /// The glass over the week that is read.
    enum Glass {
        /// Between the glass and the edges of the widget.
        static let margin = 7.0
        static let height = 168.0
        static let corner = 26.0
        /// The feet of the texts above the days: the name, the figures, and the last line.
        static let name = 35.0
        static let figure = 85.0
        static let foot = 104.0
        /// The size of the name and of what stands behind it, and the space between both.
        static let title = 17.0
        static let gap = 8.0
        /// How wide the room of the attendance rate and that of its title are.
        static let rate = 96.0
        static let rateTitle = 62.0
        /// Between the longest line of days and the right margin.
        static let rest = 34.0
        /// How far the foot of a text beside the days stands below their middle, and how far that
        /// of a text below an empty line does.
        static let beside = 5.0
        static let below = 20.0
    }

    /// The large figures on the glass.
    enum Figure {
        /// The hours, how much closer than usual their digits stand, what stands behind them, and
        /// the space between both.
        static let hours = 54.0
        static let hoursTracking = -2.4
        static let unit = 24.0
        static let gap = 8.0
        /// The attendance rate.
        static let rate = 34.0
        static let rateTracking = -1.4
    }

    /// The days on the glass.
    enum Day {
        static let middle = 138.0
        static let height = 36.0
        static let corner = 7.0
        /// What stays free at both sides of a day.
        static let air = 1.5
        /// How long the notches at the target are.
        static let notch = 4.5
        /// How far the mark of today stands below its day, and how wide it is.
        static let mark = 6.5
        static let markWidth = 12.0
    }

    /// The list of weeks below the glass.
    enum List {
        /// The middle of the first week, and from there to the next one.
        static let first = 190.5
        static let pitch = 31.0
        /// How high the days are, where they begin, and what they leave free up to the right
        /// margin.
        static let day = 13.0
        static let left = 74.0
        static let rest = 44.0
        /// How far outside the days the notches begin.
        static let start = 2.0
        /// How far the foot of a text stands below the middle.
        static let foot = 4.6
        /// Between the days and the texts beside them.
        static let gap = 4.0
    }

    /// The month and the year at the foot, each from the foot of its texts to the middle of its
    /// line.
    enum Foot {
        static let month = 325.0...336.5
        static let year = 366.0...377.5
        /// The level hairlines above both, and from one to the other.
        static let upper = 302.0
        static let lower = 344.0
        static let pitch = 41.0
        /// The ends of the upright hairline.
        static let upright = 315.0...378
        /// Both rows.
        static let rows = [MediumPlaces.Row(month), MediumPlaces.Row(year)]
    }

    /// The foot of the glass, in which the first week of the list is seen once more.
    enum Seam {
        /// How high it is, how flat it draws what lies below the glass, and how strong that is.
        static let height = 13.0
        static let part = 0.325
        static let strength = 0.45
    }

    /// The height of the drawn widget, and what lies between its texts and its sides.
    static let height = 394.0
    static let side = 20.0

    /// The middles of the empty rails without a figure, one for each line.
    static let rails =
        [Day.middle] + (0..<WidgetPage.Form.large.listedWeeks).map { middle(of: .row($0)) }
        + Foot.rows.compactMap(\.line)

    /// The greys at the top and at the foot of the widget, darker than the glass on it.
    private static let top: TonePalette.Grey = (0xF7, 0x1E)
    private static let bottom: TonePalette.Grey = (0xEA, 0x0D)

    /// Returns the box of the glass.
    static func glass(in size: CGSize) -> CGRect {
        CGRect(
            x: Glass.margin,
            y: Glass.margin,
            width: size.width - Glass.margin - Glass.margin,
            height: Glass.height,
        )
    }

    /// Returns the middle of the days of a week.
    static func middle(of place: WidgetPage.Week.Place) -> Double {
        switch place {
        case .glass: Day.middle
        case .row(let index): List.first + Double(index) * List.pitch
        }
    }

    /// Returns what lies behind the widget.
    static func ground(_ palette: TonePalette) -> LinearGradient {
        LinearGradient(
            colors: [palette.color(of: top), palette.color(of: bottom)],
            startPoint: .top,
            endPoint: .bottom,
        )
    }
}
