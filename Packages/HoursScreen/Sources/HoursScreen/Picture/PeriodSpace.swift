public import HoursCore

/// The room that the texts of a month or a year have in its row at one moment, with the forms that
/// fit into it.
///
/// Only month and year side by side have so little room that they need shorter ones. In the column
/// everything stands in full, and on the sheet nothing stands behind the name.
///
/// It says nothing of the week under the cursor, so it stays the same while the strip runs.
public struct PeriodSpace: Hashable, Sendable {
    private typealias Title = Design.PeriodTitle

    /// The space that the name and the hours share, without the least one between them, or nil
    /// where they stand on two lines, and in the column, where they always have room.
    let line: Double?
    /// How the name is written.
    let name: TextStyle
    /// How far the hours have gone below the name for the days on site, from 0 to 1.
    let below: Double
    /// The space for the days that a month still needs, or nil where they always have room.
    let note: Double?
    /// How much is seen of the sign before its days on site that closes them, from 0 to 1.
    ///
    /// It stands there only where the days of the week always do. In the column it stands behind
    /// the days of which the rate is made.
    public let sign: Double
    /// How much is seen of these days in words, from 1 in the column to 0 in a page, which has no
    /// room for them.
    public let split: Double

    /// Whether this chooses the forms of the texts.
    ///
    /// Where it does not, everything stands in full and gets a little smaller to fit.
    public var choosesForms: Bool { note != nil }

    /// Returns the name of the month or the year, or its short form, such as “Sep”, when the whole
    /// name would come too near to the hours at the end of its line.
    ///
    /// - Parameters:
    ///   - row: The month or the year.
    ///   - hours: The width of its hours and its target as they are drawn.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: The name, which fades when another form takes its place.
    public func title(
        of row: PeriodRow,
        before hours: Double,
        width: (String, TextStyle) -> Double,
    ) -> String {
        guard let line, width(row.name.title, name) + hours > line else { return row.name.title }
        return row.name.shortTitle
    }

    /// Returns the part of their size in which the hours and the target are drawn, so that they
    /// stay clear of the shortest form of the name.
    ///
    /// - Parameters:
    ///   - hours: Their width in their whole size.
    ///   - row: The month or the year.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: A part of at most 1, which goes to 1 while the hours go below the name.
    public func size(
        ofHours hours: Double,
        behind row: PeriodRow,
        width: (String, TextStyle) -> Double,
    ) -> Double {
        guard let line else { return 1 }
        let part = (line - width(row.name.shortTitle, name)) / max(hours, 1)
        return min(part, 1).mixed(with: 1, below)
    }

    /// Returns the days that the month still needs in words, or in their short form, such as “10
    /// more”, when the words would touch the frame around the open days on site.
    ///
    /// - Parameters:
    ///   - remaining: The days, which end where the days on site end.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: The words, which fade when another form takes their place.
    public func text(
        of remaining: RemainingDays,
        width: (String, TextStyle) -> Double,
    ) -> String {
        guard let note, width(remaining.text, Title.note) > note else { return remaining.text }
        return remaining.shortText
    }
}

extension Room {
    /// Returns the room of the texts of a month or a year above the strip.
    public func space(_ pose: Pose, of unit: Period.Unit) -> PeriodSpace {
        typealias Title = Design.PeriodTitle
        let (heights, columns) = (heights(pose), columns(pose, of: unit))
        let row = unit == .month ? heights.month : heights.year
        let way = arrangementWay(pose)
        let isWide = way.page > 0
        let share = unit == .month ? pose.monthShare : pose.yearShare
        let below = pose.shareAbove.part(of: Title.hoursGoDown)
        let isOneLine = isWide && row.stacked < 1.0.half && below < 1
        return PeriodSpace(
            line: isOneLine ? columns.hours - columns.left - Title.gap : nil,
            name: TextStyle(size: row.nameSize, weight: .semibold),
            below: below,
            note: isWide ? columns.shareEnd - columns.line - Title.noteAir : nil,
            sign: share.clamped(to: 0...1) * way.rows,
            split: way.splits,
        )
    }
}
