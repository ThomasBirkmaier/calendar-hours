import CoreGraphics
import HoursScreen

extension HomeMeasures {
    /// Returns where VoiceOver stops above the strip, in the order in which it goes.
    ///
    /// What stands behind a figure and belongs to it has the box of this figure.
    func stops(of figures: HomeFigures) -> [VoiceStop] {
        let buttons = [figures.today?.button.tap, figures.rules.tap, figures.settings.tap]
        let elements = SpokenHome(.figures(figures)).elements
            .filter { $0.tap == nil || !buttons.contains($0.tap) }
        let boxes = boxes(of: figures)
        var last = boxes.first?.box ?? .zero
        return elements.enumerated()
            .map { index, element in
                last = element.tap.flatMap { box(of: $0, among: boxes) } ?? last
                return VoiceStop(id: index, element: element, box: last)
            }
    }

    /// Returns the box of what can be tapped, or nil when it stands beside a figure.
    private func box(of tap: Tap, among boxes: [FigureBox]) -> CGRect? {
        guard case .step(let step) = tap else { return nil }
        if let figure = boxes.first(where: { $0.id == step }) { return figure.box }
        return switch step {
        case .tap(.other), .tap(.others):
            box(from: columns.left, to: columns.right, top: heights.others, foot: heights.strip)
        default: nil
        }
    }
}
