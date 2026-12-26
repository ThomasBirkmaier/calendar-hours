import HoursCore

@testable import HoursScreen

/// The boxes of the texts and bars that are seen above the strip at a moment, by their names.
struct Standing {
    private let boxes: [String: Box]
    /// The frame around what is open, the glass, and nine weeks of the strip with this one in the
    /// middle, which may lie on something else.
    private let around: [String: Box]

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
        boxes = places.merging(Self.commutes(room, pose)) { box, _ in box }
        let day = Weeks.thursday(of: pose.nearestWeek)
        let scale = StripScale(pose, telling: day, in: room.stripSpace(pose), on: room.pixels)
        let ends = [-4, 4].map { scale.middle(of: pose.nearestWeek + $0) }
        var others = [
            "glass": RunnerShape(on: scale).box,
            "weeks": Box(
                left: ends[0],
                top: scale.frame.top,
                width: ends[1] - ends[0],
                height: scale.frame.height,
            ),
        ]
        others["frame"] = room.frames(pose).first { $0.opacity > 0.01 }?.block
        around = others
    }

    /// Returns the boxes of the times with the commute that are seen below the hours.
    private static func commutes(_ room: Room, _ pose: Pose) -> [String: Box] {
        let places = Period.Unit.allCases.compactMap { unit -> (String, Box)? in
            let place = room.placeOfCommute(in: unit, pose)
            guard place.opacity > 0.01 else { return nil }
            let left = room.columns(pose, of: unit).left
            let box = Box(left: left, top: place.foot - 10, width: 130, height: 10)
            return ("commute of the \(unit)", box)
        }
        return Dictionary(uniqueKeysWithValues: places)
    }

    /// Returns what goes further than a length to another moment, and how far, or nil for nothing.
    func jump(to next: Self, most length: Double) -> String? {
        let goals = next.boxes.merging(next.around) { box, _ in box }
        for (name, box) in (boxes.sorted { $0.key < $1.key } + around.sorted { $0.key < $1.key }) {
            guard let other = goals[name] else { continue }
            let ways = [
                box.left - other.left, box.top - other.top, box.right - other.right,
                box.bottom - other.bottom,
            ]
            if let way = ways.max(by: { abs($0) < abs($1) }), abs(way) > length {
                return "\(name) \((way * 100).rounded() / 100)"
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
