import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// Returns where VoiceOver stops above the strip and on it, in the order in which it goes.
    ///
    /// What only belongs to a figure has the box of this figure. No two boxes that can be tapped
    /// cover each other, so a finger that explores the screen finds all of them.
    func stops(of figures: HomeFigures) -> [VoiceStop] {
        let buttons = [figures.today?.button.tap, figures.rules.tap, figures.settings.tap]
        let elements = SpokenHome(.figures(figures)).elements
            .filter { $0.tap == nil || !buttons.contains($0.tap) }
        let boxes = boxes(of: figures, for: elements.compactMap(\.tap))
        var (last, numbers) = (Tap?.none, [Tap?: Int]())
        return elements.enumerated()
            .map { order, element in
                last = element.tap ?? last
                let number = numbers[last, default: 0]
                numbers[last] = number + 1
                return VoiceStop(
                    id: VoiceName(tap: last, number: number),
                    order: order,
                    element: element,
                    box: last.flatMap { boxes[$0] } ?? freeBoxOfCause,
                )
            }
    }

    /// Returns a box for everything that can be tapped.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says.
    ///   - taps: What the elements do, in their order.
    /// - Returns: The boxes by what a tap in them does.
    private func boxes(of figures: HomeFigures, for taps: [Tap]) -> [Tap: CGRect] {
        var found = boxes(of: figures).map { (Tap.step($0.id), $0.box) }
        if case .cause(let cause) = figures.week.note, let tap = cause.button.tap {
            found.append((tap, freeBoxOfCause))
        }
        let known = Set(found.map(\.0))
        let others = taps.filter { !known.contains($0) && $0.isOfOthers }
        let line = box(
            from: columns.left,
            to: columns.right,
            top: heights.others,
            foot: heights.strip,
        )
        // The days, weeks and months that are open stand on the strip, one behind the other.
        let days = taps.filter { !known.contains($0) && !$0.isOfOthers }
        let strip = CGRect(x: 0, y: heights.strip, width: width, height: foot - heights.strip)
        found += zip(others, line.columns(others.count))
        found += zip(days, strip.columns(days.count))
        return Dictionary(found) { first, _ in first }
    }
}
