import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The frame around the figure that is open in a page and in a sheet.
struct WideFrameTests {
    private static let page = Size(width: 860, height: 600)
    private static let sheet = Size(width: 1_120, height: 720)
    private static let large = Size(width: 1_512, height: 944)
    private static let units = [Period.Unit.week, .month, .year]

    /// Returns the only frame with something open, or nil when there is none or more.
    private func frame(_ open: Place.Open?, in room: Room, onSite: Double = 1) -> Box? {
        let pose = Pose.resting(open, in: room.arrangement).with(.onSite, onSite)
        let frames = room.frames(pose)
        return frames.count == 1 ? frames[0].block : nil
    }

    /// Returns whether a box goes from a corner to another one, but for a pixel of the display.
    private func goes(_ box: Box?, from start: (Double, Double), to end: (Double, Double)) -> Bool {
        guard let box else { return false }
        let ways = [
            box.left - start.0, box.top - start.1, box.right - end.0, box.bottom - end.1,
        ]
        return ways.allSatisfy { abs($0) < 0.76 }
    }

    /// Returns whether a frame goes around a box, but for a pixel of the display.
    private func isAlike(_ frame: Box?, _ box: Box) -> Bool {
        goes(frame, from: (box.left, box.top), to: (box.right, box.bottom))
    }

    @Test(arguments: [page, sheet, large])
    func `a month and a year have it on their leaf, from outside of it to the upright line`(
        window: Size
    ) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let heights = room.heights(pose)
        for (unit, row) in [(Period.Unit.month, heights.month), (.year, heights.year)] {
            let columns = room.columns(pose, of: unit)
            let left = columns.left - 12
            // A line more for the time with the commute, for which only 2026 in a sheet has room.
            let line = room.arrangement == .page ? 16.0 : unit == .month ? 12 : 0
            let foot = row.bottom + line
            let hours = frame(.hours(unit), in: room)
            #expect(goes(hours, from: (left, row.top), to: (columns.line, foot)))
            let days = frame(.attendance(unit), in: room)
            let edge = columns.right + 12
            #expect(goes(days, from: (columns.line, row.top), to: (edge, row.bottom)))
            // Those of a calendar have none.
            let sport = frame(.other(.init("Sport"), unit), in: room)
            #expect(goes(sport, from: (left, row.top), to: (columns.line, row.bottom)))
            // Without days on site it goes around the whole leaf.
            let whole = frame(.hours(unit), in: room, onSite: 0)
            #expect(goes(whole, from: (columns.left - 12, row.top), to: (edge, row.bottom)))
        }
    }

    @Test(arguments: [
        (page, 72.0, 488.0), (Size(width: 756, height: 944), 108, 832), (sheet, 94.1, 608),
        (large, 123.9, 832),
    ])
    func `the days on site of the week have it from above the figure to above the times`(
        window: Size,
        size: Double,
        base: Double,
    ) {
        let room = Room.window(window)
        let pose = Pose.resting(in: room.arrangement)
        let (heights, columns) = (room.heights(pose), room.columns(pose))
        let top = heights.figure - size * 0.727 - 13
        let times = room.opening(.rows(5), pose).top - 13
        let foot = min(heights.line + 14, times - 15)
        let box = frame(.attendance(.week), in: room)
        #expect(goes(box, from: (columns.line, top), to: (columns.right + 12, foot)))
        // The one of a month on a sheet begins on the same line.
        if room.arrangement == .sheet {
            #expect(frame(.hours(.month), in: room)?.top == box?.top)
        }
        #expect(heights.base == base)
    }

    @Test(arguments: [page, sheet, large])
    func `each figure takes a click where its frame stands, also while it is closed`(window: Size) {
        let room = Room.window(window)
        for onSite in [1.0, 0] {
            let pose = Pose.resting(in: room.arrangement).with(.onSite, onSite)
            for unit in Self.units {
                let hours = room.box(of: unit, isOnSite: false, pose)
                let columns = room.columns(pose, of: unit)
                #expect(hours.left == columns.left - 12)
                // The hours of the week always stand, so they have no frame to compare with.
                let open = Pose.resting(.hours(unit), in: room.arrangement).with(.onSite, onSite)
                let opened = room.box(of: unit, isOnSite: false, open)
                #expect(unit == .week || isAlike(room.frames(open).first?.block, opened))
                // The time with the commute has its line only while they are open.
                #expect(opened.left == hours.left && opened.top == hours.top)
                #expect(opened.right == hours.right)
                let line = opened.bottom - hours.bottom
                #expect(onSite == 1 ? line >= 0 : line == 0)
                guard onSite == 1 else {
                    #expect(hours.right == columns.right + 12)
                    continue
                }
                let days = room.box(of: unit, isOnSite: true, pose)
                #expect(isAlike(frame(.attendance(unit), in: room), days))
                #expect(hours.right == days.left && hours.top == days.top)
                #expect(hours.bottom == days.bottom)
            }
        }
    }

    @Test(arguments: [page, sheet])
    func `the hours of the week always stand, so they have none`(window: Size) {
        let room = Room.window(window)
        for open in [nil, Place.Open.hours(.week), .settings(nil)] {
            #expect(room.frames(.resting(open, in: room.arrangement)).isEmpty)
        }
        // One that was open in the column goes on the way to the page.
        let column = Pose.resting(.hours(.week))
        let seen = [0, 0.36, 0.72, 1]
            .map { room.frames(column.with(.page, $0)).first?.opacity ?? 0 }
        #expect(seen[0] == 1 && abs(seen[1] - 0.5) < 1e-9 && seen[2] == 0 && seen[3] == 0)
    }

    @Test(arguments: [page, sheet])
    func `it travels from figure to figure and is seen all the way`(window: Size) {
        let room = Room.window(window)
        let rest = Pose.resting(in: room.arrangement)
        // From the hours of the month to the days on site of the week, and on to those of a year.
        let ways = (0...20)
            .map { step in
                let part = Double(step) / 20
                return [
                    rest.with(.monthOpen, 1 - part).with(.share, part),
                    rest.with(.share, 1).with(.yearOpen, part),
                ]
            }
        for way in [ways.map { $0[0] }, ways.map { $0[1] }] {
            let frames = way.map(room.frames)
            #expect(frames.allSatisfy { $0.count == 1 && $0[0].opacity > 0.999 })
            let boxes = frames.compactMap(\.first?.block)
            for edge in [\Box.left, \.top, \.right, \.bottom] {
                let steps = zip(boxes, boxes.dropFirst())
                    .map { $1[keyPath: edge] - $0[keyPath: edge] }
                #expect(steps.allSatisfy { $0 > -1e-9 } || steps.allSatisfy { $0 < 1e-9 })
            }
        }
    }

    @Test(arguments: [page, sheet], units)
    func `around days on site that close it goes where it is`(window: Size, unit: Period.Unit) {
        let room = Room.window(window)
        var screen = Screen.on()
        screen.adapt(to: room, at: start)
        screen.take(.tap(.attendance(unit)), at: start)
        let rest = start + 9
        let frame = room.frames(screen.pose(at: rest)).first?.block
        screen.take(.back, at: rest)
        for seconds in stride(from: 0, through: 0.4, by: 0.02) {
            let frames = room.frames(screen.pose(at: rest + seconds))
            #expect(frame != nil && frames.allSatisfy { $0.block == frame })
        }
    }

    @Test
    func `on the way from a page to a sheet that of the month goes and comes with its texts`() {
        let room = Room.window(Self.sheet)
        let ways = (0...50)
            .map { step in
                Pose.resting(.hours(.month), in: .page).with(.sheet, Double(step) / 50)
            }
        for pose in ways {
            let (frame, seen) = (room.frames(pose).first, room.heights(pose).month.seen)
            #expect(abs((frame?.opacity ?? 0) - seen) < 1e-9)
        }
    }

    @Test(arguments: units)
    func `the words above the days on site make room for a chevron while these are open`(
        unit: Period.Unit
    ) {
        for (window, wide) in [(Size(width: 440, height: 700), 0.0), (Self.page, 1)] {
            let room = Room.window(window)
            let way = room.besideChevron(.resting(.attendance(unit), in: room.arrangement))
            #expect(way == (unit == .week ? 17 * wide : 0))
            #expect(room.besideChevron(.resting(in: room.arrangement)) == 0)
        }
    }

    @Test(arguments: [400.0, 440, 664])
    func `in the column of a window open days on site take the place of the words above them`(
        width: Double
    ) {
        let room = Room.window(width)
        let open = Pose.resting(.attendance(.week))
        let heights = room.heights(open)
        // A digit is 0.727 of its size high.
        #expect(heights.figure - 0.727 * heights.shareSize < heights.headline)
        #expect(room.rateTitle(.resting()) == 1 && room.rateTitle(open.with(.share, 0.3)) == 0)
        #expect(room.rateTitle(open) == 0 && room.rateTitle(open.with(.page, 1)) == 1)
        let phone = Room.usual.heights(open)
        #expect(phone.figure - 0.727 * phone.shareSize > phone.headline)
        #expect(Room.usual.rateTitle(open) == 1)
    }
}
