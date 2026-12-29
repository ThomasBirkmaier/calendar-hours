public import HoursCore

extension Room {
    /// Everything as it stands at rest in a page, and in a sheet.
    var restOfPage: WideRoom { WideRoom(pageIn: size) }
    var restOfSheet: WideRoom { WideRoom(sheetIn: size) }

    /// Returns everything as it stands at one moment.
    public func heights(_ pose: Pose) -> Heights {
        var heights = heightsWithOthers(pose)
        let isWide = arrangementWay(pose).hasPlacesOfPage
        let goes = isWide ? Design.Curtain.othersGo : Design.Settings.othersGo
        heights.othersSeen *= 1 - pose.settings.part(of: goes)
        return heights
    }

    /// Returns the same while the settings leave the other calendars where they are.
    private func heightsWithOthers(_ pose: Pose) -> Heights {
        let (way, before) = (arrangementWay(pose), heightsBeforeSheet(pose))
        guard way.page > 0, way.sheet > 0 else { return before }
        let (sheet, settings) = (restOfSheet, pose.settings.clamped(to: 0...1))
        var goal = sheet.heights
            .mixed(withHoursOf: figureAlone(sheet.heights), 1 - pose.onSite)
            .extended(inSheetBy: sheet.raiseOfYear, pose)
        let low = settingsOfSheet
        goal.month = goal.month.mixed(with: low.month, settings, sizes: settings)
        let year = goal.year.mixed(with: low.year, settings, sizes: settings)
        // As the year sinks, it pushes the other calendars ahead of itself until they are gone.
        goal.lowerOthers(by: year.bottom - goal.year.bottom)
        goal.year = year
        goal.strip = goal.strip.mixed(with: low.strip, settings)
        return before.mixed(toSheet: goal, way)
    }

    /// Returns the same without what a sheet changes, so also with the month in its row on the
    /// strip.
    func heightsBeforeSheet(_ pose: Pose) -> Heights {
        let way = arrangementWay(pose)
        var column = column(pose)
        column.opened = pose.opening
        guard way.page > 0 else { return column }
        let (page, part) = (restOfPage.heights, pose.settings.clamped(to: 0...1))
        var heights = column.mixed(
            toPage: page.mixed(withHoursOf: figureAlone(page), 1 - pose.onSite)
                .extended(inPageBy: heightOfCommute(onSite: pose.onSite), pose)
                .lowered(by: (settingsOfPage.strip - page.strip) * part),
            orOpen: open(onSite: pose.onSite).mixed(withSettings: settings, part),
            below: endOfDays(pose),
            way,
        )
        heights.opened = pose.opening.mixed(with: 1 - way.besides, way.page)
        return heights
    }

    /// Returns the columns at one moment on the leaf on which a period of a length stands above the
    /// strip.
    ///
    /// In the column they are the same for all three.
    public func columns(_ pose: Pose, of unit: Period.Unit = .week) -> Columns {
        columns(pose, of: unit, open: pose.shareAbove)
    }

    /// Returns the same with the days on site open by another part.
    func columns(_ pose: Pose, of unit: Period.Unit, open part: Double) -> Columns {
        let way = arrangementWay(pose)
        let columnsOf = { Columns(in: $0, open: part, onSite: pose.onSite) }
        let column = columnsOf(leaf)
        guard way.page > 0 else { return column }
        let page = column.mixed(with: columnsOf(restOfPage.leaf(of: unit)), way.halves)
        guard way.sheet > 0 else { return page }
        let sheet = columnsOf(restOfSheet.leaf(of: unit))
        // The month changes its leaf while nothing of it is seen.
        guard unit == .month else { return page.mixed(with: sheet, way.leaves) }
        return way.hasPlacesOfSheet ? sheet : page
    }

    /// Returns where the other calendars stand at one moment.
    public func others(_ pose: Pose) -> Box {
        let (way, heights) = (arrangementWay(pose), heights(pose))
        let ofPage = way.hasPlacesOfPage ? restOfPage.week : leaf
        let place = way.hasPlacesOfSheet ? restOfSheet.month : ofPage
        return Box(
            left: place.left,
            top: heights.others,
            width: place.right - place.left,
            height: heights.othersEnd - heights.others,
        )
    }

    /// Returns how the days of the week come loose from its line, each with a part of a row from 0
    /// to 1, and where they stand at one moment.
    func opening(_ days: [Double], _ pose: Pose) -> WeekOpening {
        let rows = rows(of: days.reduce(0, +), pose)
        return WeekOpening(
            line: rest.line,
            top: rows.top,
            row: rows.row,
            days: days,
            block: rows.block,
            clear: max(Design.DayLine.block * text, rows.block) + Design.Opening.gap,
        )
    }

    /// Returns where the times above the days of the week end, also while the days are closed.
    func footOfTimes(_ pose: Pose) -> Double {
        rows(of: Double(Design.Open.workingDays), pose).top - Design.DayScale.foot
    }

    /// Returns the rows of some days of the week at one moment.
    ///
    /// The settings press those of a page together on the row of the month.
    func rows(of days: Double, _ pose: Pose) -> DayRows {
        let (way, column) = (arrangementWay(pose), rows(of: days, onSite: pose.onSite))
        guard way.page > 0 else { return column }
        let page = column.mixed(with: restOfPage.days.rows(of: days), way.rows * way.room)
        let rows =
            way.sheet > 0
            ? page.mixed(with: restOfSheet.days.rows(of: days), way.toSheet) : page
        let goal = settings.month.top.mixed(with: settingsOfPage.month.top, way.rows * way.room)
        return rows.pressed(on: goal, settingsWay(pose).days)
    }

    /// Returns how far down the days of a week of five are at one moment.
    private func endOfDays(_ pose: Pose) -> Double {
        let count = Double(Design.Open.workingDays)
        let rows = rows(of: count, pose)
        let fall = pose.standing.part(of: 0...Design.Opening.falling)
        return rest.line.mixed(with: rows.top + rows.row * count, fall)
    }

    /// Returns where the strip lies at one moment, with the widths of its weeks.
    func stripSpace(_ pose: Pose) -> StripSpace {
        let (way, frame) = (arrangementWay(pose), strip(pose))
        let column = StripSpace(across: frame, grown: breadth, hasTitleBar: hasTitleBar)
        guard way.page > 0 else { return column }
        let index = restOfPage.index.mixed(with: restOfSheet.index, way.toSheet)
        let wide = StripSpace(
            in: frame,
            as: heightOfStrip(pose),
            on: index,
            grown: breadth,
        )
        return column.mixed(with: wide, way.rows)
    }

    /// Returns the space with the arrangement that a window has after another size.
    func following(_ last: Self) -> Self {
        guard hasTitleBar else { return self }
        var room = self
        room.arrangement = Arrangement(width: size.width, after: last.arrangement)
        return room
    }

    /// Returns how far each part is on the way from one arrangement to the next.
    func arrangementWay(_ pose: Pose) -> ArrangementWay {
        ArrangementWay(pose, across: size.width)
    }
}
