import HoursCore
import Testing

@testable import HoursScreen

/// The frame around the figure that is open.
struct RoomFrameTests {
    private let room = Room.usual

    private func frame(_ open: Place.Open?) -> Mark? { room.frame(.resting(open)) }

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
        let (open, columns) = (room.open, room.columns(.resting(.hours(.week))))
        let mark = frame(.hours(.week))
        #expect(isNear(mark?.block, 8, open.headline - 21, columns.line, open.figure + 13))
        #expect(mark?.tone == .edge && mark?.opacity == 1 && (mark?.outline ?? 0) > 0)
        #expect(mark?.corners == Corners(upper: 12, lower: 12))
    }

    @Test(arguments: [Period.Unit.month, .year])
    func `a month and a year have it around their row`(unit: Period.Unit) {
        let (rest, line) = (room.rest, room.columns(.resting()).line)
        let top = rest.month + (unit == .year ? rest.row : 0)
        #expect(isNear(frame(.hours(unit))?.block, 8, top, line, top + rest.row))
        #expect(frame(.other(.init("Sport"), unit)) == frame(.hours(unit)))
        #expect(frame(.remaining) == frame(.attendance(.month)))
        let columns = room.columns(.resting(.attendance(unit)))
        #expect(isNear(frame(.attendance(unit))?.block, columns.line, top, 432, top + rest.row))
    }

    @Test
    func `the days on site of a week have it down to the row of the month`() {
        let (rest, columns) = (room.rest, room.columns(.resting(.attendance(.week))))
        let box = frame(.attendance(.week))?.block
        #expect(isNear(box, columns.line, rest.headline - 21, 432, rest.month))
    }

    @Test(arguments: [nil, .settings(nil)] as [Place.Open?])
    func `nothing has it at rest and in the settings`(open: Place.Open?) {
        #expect(frame(open) == nil)
    }

    @Test
    func `it goes from one figure to the next one and is seen all the way`() {
        let (month, year) = (Pose.resting(.hours(.month)), Pose.resting(.hours(.year)))
        let frames = stride(from: 0.0, through: 1, by: 0.05)
            .map { part in
                room.frame(month.with(.monthOpen, 1 - part).with(.yearOpen, part))
            }
        #expect(frames.first == room.frame(month) && frames.last == room.frame(year))
        #expect(frames.allSatisfy { ($0?.opacity ?? 0) > 0.999 })
        let tops = frames.compactMap(\.?.block?.top)
        #expect(tops == tops.sorted() && tops.count == frames.count)
    }

    @Test
    func `it comes with the finger that pulls the week down`() {
        let parts = [0.2, 0.6, 0.95].map { Pose.resting().with(.opening, $0) }
        let seen = parts.map { room.frame($0)?.opacity }
        #expect(seen[0] == nil && abs((seen[1] ?? 0) - 0.5) < 0.001 && seen[2] == 1)
    }

    @Test
    func `a swing beyond the ends of the way does not move it`() {
        let pose = Pose.resting(.attendance(.month))
        #expect(room.frame(pose.with(.share, 1.02).with(.monthOpen, 1.02)) == room.frame(pose))
        #expect(room.frame(.resting().with(.monthOpen, -0.02)) == nil)
    }
}
