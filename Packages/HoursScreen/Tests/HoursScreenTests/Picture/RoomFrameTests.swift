import HoursCore
import Testing

@testable import HoursScreen

/// The frame around the figure that is open.
struct RoomFrameTests {
    private let room = Room.usual

    private func frame(_ open: Place.Open?) -> Mark? {
        let frames = room.frames(.resting(open))
        return frames.count == 1 ? frames.first : nil
    }

    /// Returns whether two boxes are the same but for the pixels of the screen.
    private func isNear(
        _ box: Box?,
        _ left: Double,
        _ top: Double,
        _ right: Double,
        _ bottom: Double,
    )
        -> Bool
    {
        guard let box else { return false }
        let ways = [box.left - left, box.top - top, box.right - right, box.bottom - bottom]
        return ways.allSatisfy { abs($0) < 0.67 }
    }

    @Test
    func `the hours of the week have it between the left edge and the line of the columns`() {
        let (open, columns) = (room.open(onSite: 1), room.columns(.resting(.hours(.week))))
        let mark = frame(.hours(.week))
        #expect(isNear(mark?.block, 8, open.headline - 21, columns.line, open.figure + 29))
        #expect(mark?.tone == .edge && mark?.opacity == 1 && (mark?.outline ?? 0) > 0)
        #expect(mark?.corners == Corners(upper: 12, lower: 12))
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `a month and a year have it around their row`(unit: Period.Unit) {
        let (rest, line) = (room.rest, room.columns(.resting()).line)
        let top = rest.month.top + (unit == .year ? rest.month.height : 0)
        // Its lower edge goes with the row, which has a line more for the time with the commute.
        #expect(isNear(frame(.hours(unit))?.block, 8, top, line, top + rest.month.height + 16))
        // Above the events of a calendar the rows are narrow, and the frame stays around its own.
        let narrow = room.heights(.resting(.other(.init("Sport"), unit)))
        let edge = narrow.month.top + (unit == .year ? narrow.month.height : 0)
        #expect(
            isNear(
                frame(.other(.init("Sport"), unit))?.block,
                8,
                edge,
                line,
                edge + narrow.month.height,
            )
        )
        #expect(frame(.remaining) == frame(.attendance(.month)))
        let columns = room.columns(.resting(.attendance(unit)))
        #expect(
            isNear(
                frame(.attendance(unit))?.block,
                columns.line,
                top,
                432,
                top + rest.month.height,
            )
        )
    }

    @Test
    func `the days on site of a week have it down to the row of the month`() {
        let (rest, columns) = (room.rest, room.columns(.resting(.attendance(.week))))
        let box = frame(.attendance(.week))?.block
        #expect(isNear(box, columns.line, rest.headline - 21, 432, rest.month.top))
    }

    @Test(arguments: [nil, .settings(nil)] as [Place.Open?])
    func `nothing has it at rest and in the settings`(open: Place.Open?) {
        #expect(room.frames(.resting(open)).isEmpty)
    }

    @Test
    func `it goes from one figure to the next one and is seen all the way`() {
        let frames = stride(from: 0.0, through: 1, by: 0.05)
            .map { part in
                room.frames(.resting().with(.monthOpen, 1 - part).with(.yearOpen, part))
            }
        #expect(frames.first?.first == frame(.hours(.month)))
        #expect(frames.last?.first == frame(.hours(.year)))
        #expect(frames.allSatisfy { $0.count == 1 && $0[0].opacity > 0.999 })
        let tops = frames.compactMap(\.first?.block?.top)
        #expect(tops == tops.sorted() && tops.count == frames.count)
    }

    @Test
    func `it stays as strong on the way between the hours of a month and the days on site`() {
        let frames = stride(from: 0.0, through: 1, by: 0.05)
            .flatMap { part in
                room.frames(.resting().with(.monthOpen, 1 - part).with(.share, part))
            }
        #expect(frames.count == 21 && frames.allSatisfy { $0.opacity > 0.999 })
        #expect(frames.first == frame(.hours(.month)))
        #expect(frames.last == room.frames(.resting().with(.share, 1)).first)
    }

    @Test(arguments: [Place.Open.hours(.week), .hours(.month), .hours(.year)])
    func `without days on site the hours have it over the whole width`(open: Place.Open) {
        let with = frame(open)?.block
        let frames = room.frames(.resting(open).with(.onSite, 0))
        let box = frames.first?.block
        #expect(frames.count == 1 && frames.first?.opacity == 1)
        // There is no time with the commute then, and no room for it.
        #expect(isNear(box, 8, with?.top ?? 0, 432, (with?.bottom ?? 0) - 16))
        // On the way it ends at the hairline as long as this is on the screen.
        let way = Pose.resting(open).with(.onSite, 0.9)
        #expect(
            isNear(room.frames(way)[0].block, 8, box?.top ?? 0, 332.1, (box?.bottom ?? 0) + 14.4)
        )
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `no side of it runs through a text when days on site end while a rate is open`(
        unit: Period.Unit
    ) {
        let rate = Pose.resting(.attendance(unit))
        let start = room.frames(rate)
        for part in stride(from: 0.99, through: 0, by: -0.01) {
            let pose = rate.with(.onSite, part).with(.share, part)
            let (columns, frames) = (room.columns(pose), room.frames(pose))
            for frame in frames {
                let edges = [frame.block?.left ?? 0, frame.block?.right ?? 0]
                let isRate = edges[0] > 9
                #expect(abs(edges[isRate ? 0 : 1] - min(columns.line, 432)) < 0.67 || isRate)
                #expect(abs(edges[isRate ? 1 : 0] - (isRate ? columns.shareEnd + 12 : 8)) < 0.67)
                #expect(abs(frame.opacity - (isRate ? part : 1 - part)) < 1e-9)
                #expect(frame.block?.top == start[0].block?.top)
            }
            #expect(frames.count == (unit == .week ? 1 : 2) || part == 0)
        }
        let end = rate.with(.onSite, 0).with(.share, 0)
        #expect(room.frames(end).count == (unit == .week ? 0 : 1))
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `nothing has it while a cause withholds the days on site`(unit: Period.Unit) {
        let open = Pose.resting(.attendance(unit))
        let seen = [1, 0.5, 0].map { room.frames(open.with(.daysKnown, $0)) }
        #expect(seen[0].first?.block == seen[1].first?.block && seen[1].first?.opacity == 0.5)
        #expect(seen[2].isEmpty)
        let hours = Pose.resting(.hours(unit))
        #expect(room.frames(hours.with(.daysKnown, 0)) == room.frames(hours))
        // Nor when they leave for good meanwhile, where only that of the hours comes.
        let way = open.with(.onSite, 0.5).with(.share, 0.5)
        let frames = room.frames(way)
        #expect(frames.count == (unit == .week ? 1 : 2))
        #expect(room.frames(way.with(.daysKnown, 0)) == Array(frames.dropFirst()))
    }

    @Test
    func `it comes with the finger that pulls the week down`() {
        let parts = [0.2, 0.6, 0.95].map { Pose.resting().with(.opening, $0) }
        let seen = parts.map { room.frames($0).first?.opacity }
        #expect(seen[0] == nil && abs((seen[1] ?? 0) - 0.5) < 0.001 && seen[2] == 1)
    }

    @Test
    func `a swing beyond the ends of the way does not move it`() {
        let pose = Pose.resting(.attendance(.month))
        #expect(room.frames(pose.with(.share, 1.02).with(.monthOpen, 1.02)) == room.frames(pose))
        #expect(room.frames(.resting().with(.monthOpen, -0.02)).isEmpty)
    }
}
