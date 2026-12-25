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
            let height = place.style.foot * 2
            return Box(
                left: place.spot.left - (place.side == .trailing ? width : 0),
                top: place.spot.top - height,
                width: width,
                height: height,
            )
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
}

extension WeekDrawing {
    /// A drawing with what tells it from the same one a moment later, worked out once for all
    /// drawings that it is compared with.
    struct Look {
        /// The most that something may move at once, in points.
        private static let reach = 2.0
        /// How far something has moved, in points, when nobody could have seen it.
        private static let trace = 0.5

        let drawing: WeekDrawing
        let texts: [Text]
        private let marks: [Part]
        private let words: [Part]

        init(_ drawing: WeekDrawing) {
            self.drawing = drawing
            texts = drawing.texts
            marks = drawing.marks.map(Part.init)
            words = texts.map(Part.init)
        }

        /// Returns whether everything in it is the same as in another one but for a short way.
        func isNear(_ other: Self) -> Bool {
            hasAsMany(as: other)
                && zip(marks + words, other.marks + other.words)
                    .allSatisfy { $0.isNear($1, within: Self.reach) }
        }

        /// Returns whether everything in it is on an even way between two others.
        ///
        /// Something that has jumped on this way is as far from the middle as half of its jump.
        func isMidway(from start: Self, to end: Self) -> Bool {
            hasAsMany(as: start) && hasAsMany(as: end)
                && zip(marks + words, zip(start.marks + start.words, end.marks + end.words))
                    .allSatisfy { $0.isMidway(from: $1.0, to: $1.1, within: Self.reach / 2) }
        }

        private func hasAsMany(as other: Self) -> Bool {
            marks.count == other.marks.count && words.count == other.words.count
        }

        /// Returns the space around all that is not about the same in another one, or nil when
        /// everything is.
        func difference(from other: Self) -> Box? {
            let corners = (difference(marks, other.marks) + difference(words, other.words))
                .flatMap { part in
                    [
                        Spot(left: part.box.left, top: part.box.top),
                        Spot(left: part.box.right, top: part.box.bottom),
                    ]
                }
            return corners.isEmpty ? nil : .around(corners)
        }

        /// Returns all of both lists that the other one does not have in the same order.
        private func difference(_ own: [Part], _ other: [Part]) -> [Part] {
            own.difference(from: other) { $0.isNear($1, within: Self.trace) }
                .map { change in
                    switch change {
                    case .insert(_, let part, _), .remove(_, let part, _): part
                    }
                }
        }
    }
}
