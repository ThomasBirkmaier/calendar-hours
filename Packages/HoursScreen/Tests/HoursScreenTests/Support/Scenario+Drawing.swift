import HoursCore

@testable import HoursScreen

extension Room {
    /// A usual phone with text of the default size.
    static let usual = Self(size: Size(width: 440, height: 700))
}

extension Scenario {
    /// Returns the picture of the weeks that hold these days, or of this week alone.
    func weekPicture(_ days: Day...) -> WeekPicture {
        let known = facts
        let weeks = (days.isEmpty ? [today] : days)
            .map { (Weeks.number(of: $0), Period(.week, containing: $0)) }
        let columns = weeks.compactMap { number, week in
            WeekColumn(week, known).map { (number, $0) }
        }
        let times = weeks.compactMap { number, week in
            WeekTimes(week, known, .british).map { (number, $0) }
        }
        let strip = StripPicture(
            Dictionary(uniqueKeysWithValues: columns),
            today: today,
            formats: .british,
        )
        return WeekPicture(
            Dictionary(uniqueKeysWithValues: times),
            above: strip,
            formats: .british,
        )
    }

    /// Returns what is seen of this week in a pose with a part of its days open.
    func drawing(opening: Double = 0, in room: Room = .usual) -> WeekDrawing {
        weekPicture()
            .drawing(
                Pose.resting(on: today).with(.opening, opening),
                in: room,
                week().note,
                width: Ruler.width(of:_:),
            )
    }
}

extension WeekDrawing {
    /// The texts that are drawn, with their marks.
    var labels: [(text: String, mark: Mark)] {
        marks.compactMap { mark in mark.label?.texts.first.map { ($0, mark) } }
    }
    /// The boxes of the days and events, filled or not, in the order of their places.
    var blocks: [Box] {
        marks.filter { $0.tone == .site || $0.tone == .home }
            .compactMap(\.space)
            .sorted { ($0.top, $0.left) < ($1.top, $1.left) }
    }
}

extension Mark {
    /// The space of a block or of an outline, or nil for another form.
    var space: Box? { points.isEmpty ? block : .around(points) }
}
