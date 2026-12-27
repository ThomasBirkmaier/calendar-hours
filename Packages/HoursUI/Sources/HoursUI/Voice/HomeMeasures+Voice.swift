import CoreGraphics
import HoursCore
import HoursScreen

extension HomeMeasures {
    /// Something at which VoiceOver stops, and the place where it draws its frame.
    struct VoiceStop: Identifiable, Equatable {
        private static let button = 1.0
        private static let sheet = 2.0

        /// What tells it from all others.
        let id: VoiceName
        /// Its place in the order.
        let order: Int
        /// What is spoken.
        let element: SpokenHome.Element
        /// Where it lies on the screen.
        let box: CGRect
        /// Whether the titles of an open calendar or of the work are spoken before it.
        let isBehindEvents: Bool
        /// Whether it stands on the sheet of a day, above the other days.
        let isOnSheet: Bool

        /// How high it lies: what can be tapped above what is only read, and the sheet above all.
        var layer: Double {
            if isOnSheet { Self.sheet } else { element.tap == nil ? 0 : Self.button }
        }

        /// What a tap opens, or what stands there for good, or nil for what only is read.
        private var opened: Place.Open? {
            if element.subject == .hoursOfWeek { return .hours(.week) }
            guard case .step(.tap(let open)) = element.tap else { return nil }
            return open
        }

        /// The name by which a test finds the hours or the days on site of a period, or nil for
        /// everything else.
        var identifier: String? {
            switch opened {
            case .hours(let unit): "hours of the \(unit)"
            case .attendance(let unit): "days on site of the \(unit)"
            default: nil
            }
        }
    }

    /// The row of the other calendars, as long as only a line of them is on show.
    ///
    /// The titles of one of them can lie between it and the strip. They speak for themselves.
    private var line: CGRect {
        box(from: columns.left, to: columns.right, top: heights.others, foot: boxOfLine.maxY)
    }

    /// Returns where VoiceOver stops above the strip and on it, in the order in which it goes.
    ///
    /// The buttons at the foot and the notices between them speak for themselves.
    ///
    /// What only belongs to a figure has the box of this figure. No two boxes that can be tapped
    /// cover each other, so a finger that explores the screen finds all of them. Only the events of
    /// a day lie above other days, as they do for the eye.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - days: Where the rows of the days lie while the week is open, or always in a page and in
    ///     a sheet.
    ///   - cause: The word that leads to absent figures, or nil when it is not seen.
    ///   - openDay: The day whose events are open, or nil.
    ///   - lineup: The work and the calendars that have room in their line. What it leaves out
    ///     leads to the list of all.
    /// - Returns: The stops.
    func stops(
        of figures: HomeFigures,
        _ days: [DayPlace],
        _ cause: NotePlace.Word?,
        _ openDay: OpenDay?,
        _ lineup: OthersLineup?,
    ) -> [VoiceStop] {
        let hasWork = lineup?.work != nil
        let elements = SpokenHome(.figures(figures), showing: lineup?.line, hasWork: hasWork)
            .figures
        let boxOfCause = boxOfCause(with: cause, above: days)
        let boxes = boxes(
            of: figures,
            days,
            boxOfCause,
            lineup,
            for: elements.compactMap(\.tap).filter { !$0.isOfTitle },
        )
        var (last, numbers) = (Tap?.none, [Tap?: Int]())
        var subject = SpokenHome.Element.Subject?.none
        let open = elements.firstIndex { $0.tap?.isOfTitles == true && $0.disclosure == .open }
        return elements.enumerated()
            .compactMap { order, element in
                last = element.tap ?? last
                if element.tap != nil || element.subject != nil { subject = element.subject }
                // The titles and their events speak for themselves.
                if last?.isOfTitle == true || element.tap == nil && last?.isOfOthers == true {
                    return nil
                }
                // Behind the last day come the texts of the day that is open.
                let isOfOpenDay = element.tap == nil && last?.isOfDay == true
                if isOfOpenDay { last = openDay.map { .step($0.row.step) } ?? last }
                let number = numbers[last, default: 0]
                numbers[last] = number + 1
                return VoiceStop(
                    id: VoiceName(tap: last, number: number),
                    order: order,
                    element: element,
                    box: (isOfOpenDay ? openDay?.box(ofText: number - 1) : nil)
                        ?? subject.flatMap { box(of: $0, days) }
                        ?? last.flatMap { boxes[$0] } ?? boxOfCause,
                    isBehindEvents: open.map { order > $0 } ?? false,
                    // The name of the day lies in its row, below the button that closes the sheet.
                    isOnSheet: isOfOpenDay && number > 1,
                )
            }
    }

    /// Returns a box for everything that can be tapped.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - rows: Where the rows of the days lie.
    ///   - boxOfCause: Where VoiceOver finds why figures are absent.
    ///   - lineup: The calendars that have room in their line.
    ///   - taps: What the elements do, in their order.
    /// - Returns: The boxes by what a tap in them does.
    private func boxes(
        of figures: HomeFigures,
        _ rows: [DayPlace],
        _ boxOfCause: CGRect,
        _ lineup: OthersLineup?,
        for taps: [Tap],
    ) -> [Tap: CGRect] {
        var found = boxes(of: figures, rows).map { (Tap.step($0.id), $0.box) }
        if case .cause(let cause) = figures.week.note, let tap = cause.button.tap {
            found.append((tap, boxOfCause))
        }
        if isListed {
            found += figures.others.map(boxesOfList) ?? []
        } else if let lineup, !places.isEmpty {
            found += boxes(of: lineup)
        } else {
            let calendars = taps.filter(\.isOfOthers)
            found += zip(calendars, line.columns(calendars.count))
        }
        let known = Set(found.map(\.0))
        // What is open on the strip stands there one behind the other: the weeks of a month, the
        // months of a year, or the days behind a rate. The days of the week stand above it.
        let parts = taps.filter { !known.contains($0) && !$0.isOfNextEvent }
        let strip = CGRect(x: 0, y: heights.strip, width: width, height: foot - heights.strip)
        found += zip(parts, strip.columns(parts.count))
        return Dictionary(found) { first, _ in first }
    }
}
