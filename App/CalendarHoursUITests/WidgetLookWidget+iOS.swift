import CoreGraphics

/// Scratch: the widget of seven weeks on the Home Screen, as VoiceOver finds it.
struct WidgetLookWidget {
    /// Places of the widget that was drawn, see `docs/design/widgets.md`.
    private enum Drawn {
        static let (width, height) = (378.0, 394.0)
        /// The middle of the figures above the columns.
        static let head = (189.0, 80.0)
        /// The upper edge of a column for a finger, its height and its middle.
        static let (top, tall, middle) = (127.0, 178.0, 216.0)
        /// The left edge of the first one and its middle, and from one to the next.
        static let first = 5.83
        static let firstMiddle = 32.0
        static let pitch = 52.33
    }

    /// Sizes on the screen, by which the parts are told from others.
    private enum Seen {
        static let columnWidths = 44.0...62.0
        static let columnHeights = 150.0...200.0
        static let widths = 330.0...400.0
        static let heights = 340.0...430.0
        static let leastHead = 100.0
    }

    /// Where it lies on the screen, in points.
    let frame: CGRect
    /// What the figures of the week that is read speak, or an empty text without any.
    let glass: String
    /// What the columns speak that a finger can tap, from the left to the right.
    let columns: [String]
    /// Whether each of them is a button.
    let hasButtons: Bool
    /// What the month and the year speak.
    let periods: [String]

    /// The name of the week that is read, such as “Week 41, 5 to 11 October”.
    var week: String { WidgetLookWeeks.name(of: glass) }
    /// The middle of the figures on the screen.
    var middleOfGlass: CGPoint { point(at: CGPoint(x: Drawn.head.0, y: Drawn.head.1)) }

    /// Finds the widget among everything that is on a screen, or nil when it is not there.
    init?(_ parts: [WidgetLookPart], onScreen width: Double) {
        let seen = parts.filter { $0.frame.minX >= 0 && $0.frame.maxX <= width }
            .sorted { $0.frame.minX < $1.frame.minX }
        let weeks = seen.filter { part in
            part.isWeek && Seen.columnWidths.contains(part.frame.width)
                && Seen.columnHeights.contains(part.frame.height)
        }
        // The text of a button could be there a second time inside of it.
        let own = weeks.enumerated()
            .filter { place, week in !weeks.prefix(place).contains { $0.label == week.label } }
            .map(\.element)
        guard let place = Self.place(of: own.first, among: seen) else { return nil }
        let speaking = seen.filter { part in
            let middle = CGPoint(x: part.frame.midX, y: part.frame.midY)
            return place.contains(middle) && part.label.contains(": ")
        }
        // Inside of a widget, a look at the screen tells the places in the widget alone.
        let box = seen.map(\.frame)
            .first { box in
                box.minX > 0 && Seen.widths.contains(box.width) && Seen.heights.contains(box.height)
            }
        frame = place.offsetBy(
            dx: (box?.minX ?? place.minX) - place.minX,
            dy: (box?.minY ?? place.minY) - place.minY,
        )
        glass = speaking.first { $0.isWeek && $0.frame.width > Seen.leastHead }?.label ?? ""
        columns = own.map(\.label)
        hasButtons = own.allSatisfy { column in
            weeks.contains { $0.label == column.label && $0.isButton }
        }
        periods = speaking.filter { !$0.isWeek }.map(\.label)
    }

    /// Returns the box of the widget by its first column, or by its size when it says nothing.
    private static func place(
        of first: WidgetLookPart?,
        among parts: [WidgetLookPart],
    ) -> CGRect? {
        guard let first, let back = WidgetLookWeeks.back(of: first.label) else {
            let box = parts.map(\.frame)
                .first { Seen.widths.contains($0.width) && Seen.heights.contains($0.height) }
            return box.map { box in
                let height = box.width * Drawn.height / Drawn.width
                return CGRect(x: box.minX, y: box.minY, width: box.width, height: height)
            }
        }
        let scale = first.frame.height / Drawn.tall
        let index = Double(WidgetLookWeeks.earlier - back)
        return CGRect(
            x: first.frame.minX - (Drawn.first + index * Drawn.pitch) * scale,
            y: first.frame.minY - Drawn.top * scale,
            width: Drawn.width * scale,
            height: Drawn.height * scale,
        )
    }

    /// Returns the middle of the column of a week on the screen, counted back from the present one.
    func middle(ofWeek week: Int) -> CGPoint {
        let index = Double(WidgetLookWeeks.earlier - week)
        let left = Drawn.firstMiddle + index * Drawn.pitch
        return point(at: CGPoint(x: left, y: Drawn.middle))
    }

    private func point(at place: CGPoint) -> CGPoint {
        CGPoint(
            x: frame.minX + place.x * frame.width / Drawn.width,
            y: frame.minY + place.y * frame.height / Drawn.height,
        )
    }
}
