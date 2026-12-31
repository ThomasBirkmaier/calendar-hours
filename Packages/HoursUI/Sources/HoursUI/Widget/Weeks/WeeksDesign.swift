import CoreGraphics
import HoursScreen

/// The sizes and places of the widget of seven weeks, in points of the widget that was drawn.
///
/// Its height and its margins are those of the large widget.
enum WeeksDesign {
    /// The name of the week that is read, its attendance rate and its large figure.
    enum Head {
        /// The feet of both lines.
        static let name = 37.0
        static let figure = 112.0
        /// The size of the first line, and what it has if its texts need more room.
        static let title = 17.0
        static let smallerTitle = 15.0
        static let leastTitle = 13.0
        /// The space between its texts.
        static let gap = 8.0
        /// How far the large figure goes over the side.
        static let over = 3.0
    }

    /// The large figure.
    enum Figure {
        /// How large it is, how much closer than usual its digits stand, what stands behind it, and
        /// the space between both.
        static let size = 76.0
        static let tracking = -3.4
        static let unit = 25.0
        static let gap = 9.0
    }

    /// The days beside the large figure.
    enum Day {
        /// How wide a bar is, and from one to the next one.
        static let width = 10.0
        static let pitch = 17.5
        /// The foot of the bars, and how high the highest one is.
        static let foot = 97.0
        static let height = 40.0
        static let corner = 3.0
        /// The lowest bar, and the dot of a day without hours.
        static let least = 2.0
        static let dot = 4.0
        /// How large the letters are.
        static let letter = 11.0
        /// Between the figure and the first bar.
        static let gap = 10.0
    }

    /// The columns.
    enum Column {
        static let width = 24.0
        /// The foot of the columns, and how high the highest one is.
        static let foot = 274.0
        static let height = 136.0
        /// The corners outside, and those where both parts of a column meet.
        static let corner = 5.0
        static let innerCorner = 1.5
        /// What stays free between both parts, and the lowest part.
        static let gap = 2.0
        static let least = 2.0
        /// The dot of a week that is off as a whole.
        static let dot = 6.0
        /// The foot of the names, and how large they are.
        static let name = 293.0
        static let nameSize = 13.0
    }

    /// The line of the target hours behind the columns.
    enum Target {
        /// How far from the edge between two weeks its curve begins, as a part of their distance.
        static let reach = 0.17
        /// How far beside a column the notches on the glass begin, and how long they are.
        static let start = 2.5
        static let notch = 5.0
    }

    /// The glass over the week that is read.
    enum Glass {
        static let top = 127.0
        static let width = 48.0
        static let height = 178.0
        static let corner = 18.0
    }

    /// The month and the year.
    enum Foot {
        /// The feet of the names and of the hours.
        static let name = 349.0
        static let hours = 370.0
        /// How large the names and the hours are.
        static let nameSize = 13.0
        static let hoursSize = 17.0
        /// The upper edge of what VoiceOver finds there, and the least space between both.
        static let top = 330.0
        static let gap = 12.0
    }

    /// The middle of the empty rail without a figure.
    static let rails = [Column.foot]

    /// Returns the distance from one column to the next one.
    static func pitch(in measures: WidgetMeasures) -> Double {
        let earlier = Double(WidgetPage.Form.sevenWeeks.listedWeeks)
        return (measures.right - measures.left - Column.width) / earlier
    }

    /// Returns the middle of a column.
    static func middle(of index: Int, in measures: WidgetMeasures) -> Double {
        measures.left + Column.width.half + Double(index) * pitch(in: measures)
    }

    /// Returns the left edge of the first of some days, the last of which ends at the margin.
    static func days(_ count: Int, in measures: WidgetMeasures) -> Double {
        measures.right - Day.width - Double(max(count - 1, 0)) * Day.pitch
    }

    /// Returns the height at which a part of the highest column ends.
    static func top(of part: Double) -> Double { Column.foot - part * Column.height }

    /// Returns the box of the glass over a column.
    static func glass(over index: Int, in measures: WidgetMeasures) -> CGRect {
        CGRect(
            x: middle(of: index, in: measures) - Glass.width.half,
            y: Glass.top,
            width: Glass.width,
            height: Glass.height,
        )
    }
}
