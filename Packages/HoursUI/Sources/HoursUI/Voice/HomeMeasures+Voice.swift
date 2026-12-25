import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// Something at which VoiceOver stops, and the place where it draws its frame.
    struct VoiceStop: Identifiable, Equatable {
        /// What tells it from all others.
        let id: VoiceName
        /// Its place in the order.
        let order: Int
        /// What is spoken.
        let element: SpokenHome.Element
        /// Where it lies on the screen.
        let box: CGRect
        /// Whether the events of an open calendar are spoken before it.
        let isBehindEvents: Bool

        /// The name by which a test finds the hours or the days on site of a period, or nil for
        /// everything else.
        var identifier: String? {
            guard case .step(.tap(let open)) = element.tap else { return nil }
            return switch open {
            case .hours(let unit): "hours of the \(unit)"
            case .attendance(let unit): "days on site of the \(unit)"
            default: nil
            }
        }
    }

    /// The row of the other calendars, as long as only a line of them is on show.
    ///
    /// The events of one of them can lie between it and the strip. They speak for themselves.
    private var line: CGRect {
        box(from: columns.left, to: columns.right, top: heights.others, foot: boxOfLine.maxY)
    }

    /// Returns where VoiceOver stops above the strip and on it, in the order in which it goes.
    ///
    /// The buttons at the foot and the notices between them speak for themselves.
    ///
    /// What only belongs to a figure has the box of this figure. No two boxes that can be tapped
    /// cover each other, so a finger that explores the screen finds all of them.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - days: Where the rows of the days lie while the week is open.
    /// - Returns: The stops.
    func stops(of figures: HomeFigures, _ days: [DayPlace]) -> [VoiceStop] {
        let atFoot =
            figures.notices.map(\.words) + [figures.today?.button].compactMap(\.self)
            + [figures.rules, figures.settings]
        let elements = SpokenHome(.figures(figures)).elements
            .filter { element in
                !atFoot.contains { $0.tap == element.tap && $0.spoken == element.spoken }
            }
        let boxes = boxes(of: figures, days, for: elements.compactMap(\.tap))
        var (last, numbers) = (Tap?.none, [Tap?: Int]())
        let open = elements.firstIndex { $0.tap?.isOfCalendar == true && $0.disclosure == .open }
        return elements.enumerated()
            .compactMap { order, element in
                last = element.tap ?? last
                if element.tap == nil, last?.isOfOthers == true { return nil }
                let number = numbers[last, default: 0]
                numbers[last] = number + 1
                return VoiceStop(
                    id: VoiceName(tap: last, number: number),
                    order: order,
                    element: element,
                    box: last.flatMap { boxes[$0] } ?? boxOfCause(above: days),
                    isBehindEvents: open.map { order > $0 } ?? false,
                )
            }
    }

    /// Returns a box for everything that can be tapped.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - rows: Where the rows of the days lie.
    ///   - taps: What the elements do, in their order.
    /// - Returns: The boxes by what a tap in them does.
    private func boxes(
        of figures: HomeFigures,
        _ rows: [DayPlace],
        for taps: [Tap],
    ) -> [Tap: CGRect] {
        var found = boxes(of: figures, rows).map { (Tap.step($0.id), $0.box) }
        if case .cause(let cause) = figures.week.note, let tap = cause.button.tap {
            found.append((tap, boxOfCause(above: rows)))
        }
        if isListed {
            found += figures.others.map(boxesOfList) ?? []
        } else {
            let calendars = taps.filter(\.isOfOthers)
            found += zip(calendars, line.columns(calendars.count))
        }
        let known = Set(found.map(\.0))
        // What is open on the strip stands there one behind the other: the weeks of a month, the
        // months of a year, or the days behind a rate.
        let parts = taps.filter { !known.contains($0) }
        let strip = CGRect(x: 0, y: heights.strip, width: width, height: foot - heights.strip)
        found += zip(parts, strip.columns(parts.count))
        return Dictionary(found) { first, _ in first }
    }
}
