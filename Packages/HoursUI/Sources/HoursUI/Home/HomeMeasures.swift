import Foundation
import HoursCore
import HoursScreen

/// Where everything above the strip stands at one moment, and how far what is open has opened.
///
/// It does not know which week is under the cursor. So nothing that hangs on it is made anew while
/// the strip runs.
struct HomeMeasures: Equatable {
    /// The heights and the sizes of the figures.
    let heights: Heights
    /// The columns of the week.
    let columns: Columns
    /// Where the month and the year stand.
    let month: PeriodPlace
    let year: PeriodPlace
    /// Where the time with the commute stands below the hours of the week, and the height that this
    /// line has wherever hours are open.
    let commute: CommutePlace
    let heightOfCommute: Double
    /// The width of the window.
    let width: Double
    /// The height of the window down to the lower edge of the strip.
    let foot: Double
    /// Whether the name and the dates of the week stand in a title bar and not above its figure.
    let hasTitleBar: Bool
    /// How far the hours have turned into days on site.
    let share: Double
    /// How much is seen of the title above the days on site of the week, and how far a sign behind
    /// it moves it to the left, both in a window.
    let rateTitle: Double
    let besideSign: Double
    /// From where to where the hairline goes beside the days on site of the week.
    let besideWeek: ClosedRange<Double>
    /// How much is seen of what stands behind the target of the week only where its days always
    /// stand.
    let behindTarget: Double
    /// How much room the days on site have beside the hours, from 0 to 1.
    let onSite: Double
    /// How far each part has given way to the settings.
    let settings: SettingsWay
    /// How far the titles of an other calendar or of the work are open.
    let events: Double
    /// How far a month or a year is open, from 0 to 1.
    let periodOpen: Double
    /// How much larger than by default the device shows text.
    let text: Double
    /// Whether the list of all calendars is open.
    let isListed: Bool
    /// How many pages of this list have been turned since it was opened, and since the start.
    let page: Int
    let turnedPages: Int
    /// The places in this list.
    let cells: [Box]
    /// The room for the dot of a calendar in each of them and on a sheet, and before each name in
    /// the line of a page.
    let calendarDots: CalendarCell.Space
    /// Where the other calendars stand in one line, and their places on a sheet, or none elsewhere.
    let others: Box
    let places: [Box]
    /// The boxes around the figures where the days of the week always stand, or nil elsewhere.
    let wide: WideBoxes?
    /// The pixels of the screen.
    let grid: PixelGrid

    /// Whether the days of the week always stand below its figure.
    var isWide: Bool { wide != nil }
    /// How far the week is open, from 0 to 1 and a little beyond.
    ///
    /// Where its days always stand, it is not.
    var opening: Double { heights.opened }
    /// How far the rows of month and year have become narrow, from 0 to 1.
    var narrowing: Double { heights.narrowing }

    /// Whether the days on site come or go beyond the right edge, or are not used at all.
    ///
    /// Then nothing of them fades, because all of it moves as one piece.
    var movesDaysOnSite: Bool { onSite < 1 }

    /// Creates the measures of a screen at a moment.
    ///
    /// - Parameters:
    ///   - screen: The state of the screen.
    ///   - moment: The moment that the frame shows.
    ///   - density: How many pixels lie side by side in one point of the screen.
    init(of screen: Screen, at moment: Date, density: Double) {
        let pose = screen.pose(at: moment)
        let room = screen.room
        heights = room.heights(pose)
        columns = room.columns(pose)
        let strip = room.strip(pose)
        width = strip.width
        foot = strip.bottom
        hasTitleBar = room.hasTitleBar
        share = pose.shareAbove
        rateTitle = room.rateTitle(pose)
        besideSign = room.besideChevron(pose)
        besideWeek = room.besideWeek(pose)
        behindTarget = room.besideFigure(pose)
        onSite = pose.onSite
        settings = room.settingsWay(pose)
        events = pose.events
        periodOpen = pose.periodOpen
        (page, turnedPages) = (screen.listPage, screen.turnedPages)
        text = room.text
        let place = { heights, unit in
            PeriodPlace(
                heights: heights,
                columns: room.columns(pose, of: unit),
                space: room.space(pose, of: unit),
                text: room.text,
                commute: room.placeOfCommute(in: unit, pose),
            )
        }
        commute = room.placeOfCommute(in: .week, pose)
        heightOfCommute = room.heightOfCommute(onSite: pose.onSite)
        (month, year) = (place(heights.month, .month), place(heights.year, .year))
        isListed = screen.open?.unitOfList != nil
        cells = room.calendarCells(pose)
        (others, places) = (room.others(pose), room.calendarGrid(pose))
        calendarDots = CalendarCell.Space(in: others, on: room)
        wide = room.arrangement.isWide ? WideBoxes(in: room, pose) : nil
        grid = PixelGrid(density: density)
    }

    /// Returns what a text can lose of its size where its room does not grow with the text.
    ///
    /// So it comes down to the same size on every device.
    ///
    /// - Parameter part: What it can lose with the usual size of the text.
    /// - Returns: The part that is left at the least.
    func least(_ part: Double) -> Double { part / max(text, 1) }
}
