/// How far each part of the picture is on the way from one arrangement to the next, from 0 to 1.
struct ArrangementWay {
    private typealias Page = Design.PageWay
    private typealias Sheet = Design.SheetWay

    /// How far the window is a page, and how far a sheet as far as that has room.
    let page: Double
    let sheet: Double
    /// How much room the window has for a page.
    let room: Double
    /// How much of the room it has for month and year side by side, and with that for the days
    /// below the figure of the week.
    let besides: Double
    /// How far month and year have drawn back to their halves, and the week to its leaf.
    let halves: Double
    /// How far the year has risen to the side of the month.
    let rises: Double
    private let width: Double

    /// How far figure, rows and strip have gone to their places in the page.
    var rows: Double { page.part(of: Page.rows) }
    /// How much is seen of the days in words of which a rate is made, which only the column has.
    var splits: Double { 1 - page.part(of: Page.ofWeekGoes) }
    /// How far they have gone from there to those in the sheet, and week and year to their leaves.
    var toSheet: Double { sheet.eased }
    var leaves: Double { sheet.part(of: Sheet.leaves).eased }
    /// How far the year has risen along the index line.
    var year: Double { sheet.part(of: Sheet.year).eased }

    /// Whether the other calendars have the place in the page, and with the month that on the right
    /// leaf.
    var hasPlacesOfPage: Bool { page > Page.othersChange }
    var hasPlacesOfSheet: Bool { sheet > Sheet.changes }

    /// How much of the month is seen, and how much of the other calendars.
    var monthSeen: Double {
        hasPlacesOfSheet ? sheet.part(of: Sheet.monthComes) : 1 - sheet.part(of: Sheet.goes)
    }
    var othersSeen: Double {
        let ofPage =
            hasPlacesOfPage
            ? page.part(of: Page.othersCome) * width.part(of: Page.roomForOthers)
            : 1 - page.part(of: Page.othersGo)
        let ofSheet =
            hasPlacesOfSheet ? sheet.part(of: Sheet.othersCome) : 1 - sheet.part(of: Sheet.goes)
        return ofPage * ofSheet
    }
    /// How much of the small texts of month and year is seen.
    var notes: Double { Self.notes(page) * Self.notes(sheet) }

    /// How much of the time with the commute is seen below the hours of month and year.
    ///
    /// It has gone before their rows are too low for it, and comes with the other small texts. What
    /// is left of a page in a narrow window has no room for it.
    var commute: Double {
        let ofPage =
            hasPlacesOfPage
            ? page.part(of: Design.NotesWay.come) * besides
            : 1 - page.part(of: Design.NotesWay.commuteLeaves)
        return ofPage * Self.notes(sheet)
    }

    /// How much of the index line is seen above the strip, how far it has left the place of the
    /// other calendars, and how far it has risen to the upper edge.
    ///
    /// It has a place only between month and year side by side.
    var index: Double {
        page.part(of: Page.indexComes).eased * besides
    }
    var indexLeaves: Double { sheet.part(of: Sheet.goes.upperBound...Sheet.changes) }
    var indexRises: Double { sheet.part(of: Sheet.indexRises).eased }

    /// Creates the way of a pose in a window with a width.
    init(_ pose: Pose, across width: Double) {
        self.width = width
        page = pose.page.clamped(to: 0...1)
        sheet = pose.sheet.clamped(to: 0...1) * width.part(of: Sheet.room)
        room = width.part(of: Page.room)
        halves = page.part(of: Page.halves).eased * width.part(of: Page.roomForHalves)
        besides = width.part(of: Page.roomForRise)
        rises = page.part(of: Page.rises).eased * besides
    }

    private static func notes(_ part: Double) -> Double {
        max(1 - part.part(of: Design.NotesWay.leave), part.part(of: Design.NotesWay.come))
    }
}
