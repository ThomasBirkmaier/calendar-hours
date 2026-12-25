import HoursCore

@testable import HoursScreen

extension WeekDrawing {
    /// A text beside the marks, with a name for what it stands for.
    struct Text {
        let name: String
        let place: TextAnchor
        let width: Double

        /// The space that its letters take.
        var box: Box {
            let height = place.style.size * Design.Text.foot * 2
            return Box(
                left: place.spot.left - (place.side == .trailing ? width : 0),
                top: place.spot.top - height,
                width: width,
                height: height,
            )
        }

        /// Returns whether it is the same as another one but for a short way.
        func isNear(_ other: Self, within reach: Double) -> Bool {
            name == other.name && box.isNear(other.box, within: reach)
                && abs(place.opacity - other.place.opacity) * 8 <= reach
        }
    }

    /// The texts of the rows and the note.
    ///
    /// The date does not count, because that of today is there at once.
    var texts: [Text] {
        rows.flatMap { row in
            [
                Text(name: "weekday \(row.id.weekday)", place: row.weekday, width: 24),
                Text(name: "hours \(row.id.weekday)", place: row.hours, width: 24),
            ]
        } + (note?.texts ?? []).map { Text(name: "note", place: $0.place, width: $0.width) }
    }

    /// Returns whether everything in it is the same as in another one but for a short way.
    func isNear(_ other: Self) -> Bool {
        let (own, others) = (texts, other.texts)
        return marks.count == other.marks.count && own.count == others.count
            && zip(marks, other.marks).allSatisfy { $0.isNear($1, within: 2) }
            && zip(own, others).allSatisfy { $0.isNear($1, within: 2) }
    }

    /// Returns the space around all that is not the same in another one, or nil when all is.
    func difference(from other: Self) -> Box? {
        let forms = difference(marks, other.marks) { $0.isNear($1, within: 0.01) }.map(\.bounds)
        let words = difference(texts, other.texts) { $0.isNear($1, within: 0.01) }.map(\.box)
        let boxes = forms + words
        let corners = boxes.flatMap { box in
            [Spot(left: box.left, top: box.top), Spot(left: box.right, top: box.bottom)]
        }
        return corners.isEmpty ? nil : .around(corners)
    }

    /// Returns all of both lists from the first to the last place where they are not the same.
    private func difference<Element>(
        _ own: [Element],
        _ other: [Element],
        by isSame: (Element, Element) -> Bool,
    ) -> [Element] {
        let start = zip(own, other).prefix { isSame($0, $1) }.count
        let (left, right) = (own.dropFirst(start), other.dropFirst(start))
        let end = zip(left.reversed(), right.reversed()).prefix { isSame($0, $1) }.count
        return Array(left.dropLast(end) + right.dropLast(end))
    }
}
