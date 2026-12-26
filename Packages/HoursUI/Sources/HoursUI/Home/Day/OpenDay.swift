import CoreGraphics
import HoursScreen

/// A day of the opened week with all of its events, on a sheet that lies above the other days.
struct OpenDay: Equatable {
    /// What its row says.
    let row: DayRow
    /// Where the row lies.
    let place: DayPlace
    /// The texts of the sheet, from the top down.
    let lines: [SheetLine]
    /// Where the sheet and its events stand.
    let sheet: DaySheet
    /// The outline of the sheet, whose hairline takes the place of those between the days.
    let outline: CGRect
    /// The same outline around the row alone, from which the sheet comes.
    let origin: CGRect
    /// What goes because the sheet covers it, at least in part.
    let covered: [CoveredBox]

    /// Whether not all events have room, so that they scroll.
    ///
    /// Both heights are sums of the same parts in another order, so their last digits can differ.
    var goesOn: Bool { height > sheet.events.height + SheetDesign.line }

    private var height: Double { lines.reduce(0) { $0 + height(of: $1) } }

    /// Returns whether a row lies below the sheet, at least in part, so that it is not seen.
    func hides(_ row: DayPlace) -> Bool { covered.contains { $0.id == row.id } }

    /// Returns where VoiceOver draws its frame for a text of the day.
    ///
    /// - Parameter text: The number of the text: 0 for the name of the day with what is said about
    ///   it, and from 1 on the events.
    /// - Returns: The box, which is that of the row for the name, and the end of the sheet for an
    ///   event that is not seen before the others are scrolled away.
    func box(ofText text: Int) -> CGRect {
        guard text > 0, let index = lines.firstIndex(where: { $0.id == text - 1 }) else {
            return CGRect(place.box)
        }
        let events = CGRect(sheet.events)
        let own = height(of: lines[index])
        let above = lines[..<index].reduce(0) { $0 + height(of: $1) }
        let top = min(above, max(events.height - own, 0))
        return CGRect(
            x: events.minX,
            y: events.minY + top,
            width: events.width,
            height: min(own, events.height),
        )
    }

    /// Returns the height of a text, in points.
    func height(of line: SheetLine) -> Double {
        sheet.event + Double(line.lines - 1) * sheet.line
    }
}

extension OpenDay {
    /// Puts the events of a day on a sheet, or gives nil without an open day that has a row.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - rows: The rows of the opened week.
    ///   - measures: Where everything stands.
    ///   - room: The space of the screen.
    ///   - widths: Measures the texts.
    @MainActor
    init?(
        of figures: HomeFigures,
        in rows: [DayPlace],
        _ measures: HomeMeasures,
        _ room: Room,
        _ widths: TextWidths,
    ) {
        guard let page = figures.shownDay, let first = rows.first,
            let row = figures.week.days.content?.first(where: \.isOpen),
            let place = rows.first(where: { $0.id == row.id })
        else { return nil }
        // The width of the events does not hang on how many there are.
        let width = room.sheet(around: place.box, lines: [], onSite: measures.onSite)
            .events.width
        let lines = SheetText.all(of: page)
            .map { SheetLine($0, in: width, scale: measures.text, widths) }
        let sheet = room.sheet(
            around: place.box,
            lines: lines.map(\.lines),
            onSite: measures.onSite,
        )
        let frame = CGRect(sheet.frame)
        let times = measures.boxOfTimes(above: first)
        let isClear = times.intersection(frame).height <= SheetDesign.line
        self.row = row
        self.place = place
        self.lines = lines
        self.sheet = sheet
        outline = measures.grid.frame(around: frame, width: LineWidth.hair)
        origin = measures.grid.frame(around: CGRect(place.box), width: LineWidth.hair)
        covered =
            (isClear ? [] : [CoveredBox(id: nil, times)])
            + rows.filter { $0.id != row.id && Self.reaches(frame, $0) }
            .map { CoveredBox(id: $0.id, CGRect($0.box)) }
    }

    /// Returns whether a sheet comes so close to the events of a day that they cannot stay beside
    /// it.
    ///
    /// The sheet can lie on the air at the end of a row, because nothing is seen there.
    private static func reaches(_ sheet: CGRect, _ row: DayPlace) -> Bool {
        let air = (row.box.height - row.block).half - SheetDesign.air
        return CGRect(row.box).intersection(sheet).height > max(air, SheetDesign.line)
    }
}
