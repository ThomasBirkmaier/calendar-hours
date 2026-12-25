import HoursCore

@testable import HoursScreen

/// The boxes of the texts and bars that are seen above the strip at a moment, by their names.
struct Standing {
    private let boxes: [String: Box]

    /// Which two boxes share a place, and how far one reaches into the other, or nil for none.
    var shared: String? {
        let sorted = boxes.sorted { $0.key < $1.key }
        let pairs = sorted.enumerated()
            .flatMap { index, one in sorted.dropFirst(index + 1).map { (one, $0) } }
        return pairs.first { $0.value.overlap(with: $1.value) > 0.5 }
            .map { "\($0.key) \($1.key) \($0.value.overlap(with: $1.value).rounded())" }
    }

    /// Creates the boxes of a pose with a week of five days.
    init(_ room: Room, _ pose: Pose) {
        let (heights, week) = (room.heights(pose), room.columns(pose))
        let opening = room.opening(.rows(5), pose)
        let days = (0..<5).map { opening.position(of: $0, after: pose.standing).level }
        let block = opening.block / 2
        var places = [
            "figure": week.box(
                from: heights.figure - heights.figureSize * 0.727,
                to: heights.figure,
            ),
            "days": week.box(from: (days.min() ?? 0) - block, to: (days.max() ?? 0) + block),
        ]
        for (unit, row) in [(Period.Unit.month, heights.month), (.year, heights.year)]
        where row.seen > 0 {
            // From the top of the name down to the bars.
            places["\(unit)"] = room.columns(pose, of: unit)
                .box(from: row.top + row.name - row.nameSize * 0.8, to: row.top + row.bar + 4)
        }
        // With the week open in the column, the strip has the space of the calendars.
        if heights.othersSeen > 0, heights.othersEnd - heights.others > 12 {
            let head = 12 + heights.others - heights.calendars
            places["others"] = room.others(pose).grown(by: 0, atEnds: head)
        }
        boxes = places
    }

    /// Returns what goes further than a length to another moment, and how far, or nil for nothing.
    func jump(to next: Self, most length: Double) -> String? {
        for (name, box) in boxes.sorted(by: { $0.key < $1.key }) {
            guard let other = next.boxes[name] else { continue }
            let ways = [
                box.left - other.left, box.top - other.top, box.right - other.right,
                box.bottom - other.bottom,
            ]
            if let way = ways.max(by: { abs($0) < abs($1) }), abs(way) > length {
                return "\(name) \(way.rounded())"
            }
        }
        return nil
    }
}

extension Columns {
    /// Returns a box between the margins.
    func box(from top: Double, to bottom: Double) -> Box {
        Box(left: left, top: top, width: right - left, height: bottom - top)
    }
}
