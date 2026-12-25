@testable import HoursScreen

extension WeekDrawing.Look {
    /// A mark or a text of a drawing, with all by which it moves, fades or gets another form.
    struct Part {
        /// The least box around it.
        let box: Box
        private let kind: Kind
        /// Where its edges are, how round it is, how wide its line is and how much of it is seen.
        ///
        /// A mark of which an eighth less is seen, or a line that is a quarter of a point thinner,
        /// is as far away as one that has moved by a point.
        private let numbers: [Double]

        init(_ mark: Mark) {
            let shape = mark.shape
            box = mark.bounds
            kind = Kind(
                tone: mark.tone,
                goal: mark.blend?.tone,
                texts: mark.label?.texts ?? [],
                isLine: mark.weight != nil,
            )
            numbers = [
                box.left, box.right, box.top, box.bottom, shape?.left ?? 0, shape?.right ?? 0,
                (mark.outline ?? mark.weight ?? 0) * 4, mark.opacity * 8,
                (mark.blend?.part ?? 0) * 8,
            ]
        }

        init(_ text: WeekDrawing.Text) {
            box = text.box
            kind = Kind(tone: nil, goal: nil, texts: [text.name], isLine: false)
            numbers = [box.left, box.right, box.top, box.bottom, text.place.opacity * 8]
        }

        /// Returns whether it is the same as another one but for a short way.
        func isNear(_ other: Self, within reach: Double) -> Bool {
            kind == other.kind
                && zip(numbers, other.numbers).allSatisfy { abs($0 - $1) <= reach }
        }

        /// Returns whether it is about halfway between two others that are the same as it.
        func isMidway(from start: Self, to end: Self, within reach: Double) -> Bool {
            kind == start.kind && kind == end.kind
                && numbers.indices.allSatisfy { index in
                    let middle = (start.numbers[index] + end.numbers[index]) / 2
                    return abs(numbers[index] - middle) <= reach
                }
        }
    }
}

extension WeekDrawing.Look.Part {
    /// What a part is, which never changes evenly.
    private struct Kind: Equatable {
        let tone: Tone?
        let goal: Tone?
        let texts: [String]
        let isLine: Bool
    }
}
