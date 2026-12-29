import CoreGraphics

/// Scratch: the large widget on the Home Screen, as VoiceOver finds it.
struct WidgetLookWidget {
    /// Places of the widget that was drawn, see `docs/design/widgets.md`.
    private enum Drawn {
        static let (width, height) = (378.0, 394.0)
        /// The middle of the glass, that of the first week in the list, and from there to the next.
        static let glass = 91.0
        static let first = 190.5
        static let pitch = 31.0
    }

    /// Sizes on the screen, by which the parts are told from others.
    private enum Seen {
        static let row = 24.0...42.0
        static let widths = 330.0...400.0
        static let heights = 340.0...430.0
        static let leastGlass = 100.0
    }

    /// Where it lies on the screen, in points.
    let frame: CGRect
    /// What the glass speaks, or an empty text without a glass.
    let glass: String
    /// What the weeks of the list speak, from the top to the bottom.
    let list: [String]
    /// Where these weeks lie on the screen, in points.
    private let places: [CGRect]
    /// Whether each week of the list is a button.
    let hasButtons: Bool
    /// What the month and the year speak.
    let periods: [String]

    /// The name of the week on the glass, such as “Week 41, 5 to 11 October”.
    var week: String { WidgetLookWeeks.name(of: glass) }
    /// The middle of the glass on the screen.
    var middleOfGlass: CGPoint { point(at: Drawn.glass) }

    /// Finds the widget among everything that is on a screen, or nil when it is not there.
    init?(_ parts: [WidgetLookPart], onScreen width: Double) {
        let seen = parts.filter { $0.frame.minX >= 0 && $0.frame.maxX <= width }
            .sorted { $0.frame.minY < $1.frame.minY }
        let weeks = seen.filter { $0.isWeek && Seen.row.contains($0.frame.height) }
        // The text of a button could be there a second time inside of it.
        let rows = weeks.enumerated()
            .filter { place, week in !weeks.prefix(place).contains { $0.label == week.label } }
            .map(\.element)
        guard let place = Self.place(of: rows.first, among: seen) else { return nil }
        let speaking = seen.filter { part in
            let middle = CGPoint(x: part.frame.midX, y: part.frame.midY)
            return place.contains(middle) && part.label.contains(": ")
        }
        // Inside of a widget, a look at the screen tells the places in the widget alone.
        let box = seen.map(\.frame)
            .first { box in
                box.minX > 0 && Seen.widths.contains(box.width) && Seen.heights.contains(box.height)
            }
        let shift = CGVector(
            dx: (box?.minX ?? place.minX) - place.minX,
            dy: (box?.minY ?? place.minY) - place.minY,
        )
        frame = place.offsetBy(dx: shift.dx, dy: shift.dy)
        glass = speaking.first { $0.isWeek && $0.frame.height > Seen.leastGlass }?.label ?? ""
        list = rows.map(\.label)
        places = rows.map { $0.frame.offsetBy(dx: shift.dx, dy: shift.dy) }
        hasButtons = rows.allSatisfy { row in
            weeks.contains { $0.label == row.label && $0.isButton }
        }
        periods = speaking.filter { !$0.isWeek }.map(\.label)
    }

    /// Returns the box of the widget by its first week, or by its size alone when it says nothing.
    private static func place(
        of first: WidgetLookPart?,
        among parts: [WidgetLookPart],
    ) -> CGRect? {
        guard let row = first?.frame else {
            let box = parts.map(\.frame)
                .first { Seen.widths.contains($0.width) && Seen.heights.contains($0.height) }
            return box.map { box in
                let height = box.width * Drawn.height / Drawn.width
                return CGRect(x: box.minX, y: box.minY, width: box.width, height: height)
            }
        }
        let scale = row.height / Drawn.pitch
        let top = row.midY - Drawn.first * scale
        return CGRect(x: row.minX, y: top, width: row.width, height: Drawn.height * scale)
    }

    /// Returns the middle of a row of the list on the screen, counted from 0 at the top.
    ///
    /// It is that of the button. Only while the widget does not say where all of them are, the
    /// drawing tells it.
    func middle(ofRow row: Int) -> CGPoint {
        guard places.count == WidgetLookWeeks.rows, places.indices.contains(row) else {
            return point(at: Drawn.first + Double(row) * Drawn.pitch)
        }
        return CGPoint(x: places[row].midX, y: places[row].midY)
    }

    private func point(at height: Double) -> CGPoint {
        CGPoint(x: frame.midX, y: frame.minY + height * frame.height / Drawn.height)
    }
}
