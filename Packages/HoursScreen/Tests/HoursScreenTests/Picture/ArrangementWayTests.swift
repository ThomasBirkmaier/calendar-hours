import HoursCore
import Testing

@testable import HoursScreen

/// The ways from the column to a page and from there to a sheet, forth and back, as each moment is
/// the same in both directions.
struct ArrangementWayTests {
    private static let windows = [
        Size(width: 664, height: 600), Size(width: 680, height: 944),
        Size(width: 1_024, height: 600), Size(width: 1_040, height: 720),
        Size(width: 1_039, height: 1_400), Size(width: 1_512, height: 944),
        Size(width: 680, height: 1_900), Size(width: 1_512, height: 1_700),
        Size(width: 1_080, height: 2_500),
    ]
    private static let parts = (0...100).map { Double($0) / 100 }

    /// Returns what stands at each moment of a way in a window.
    private func stands(
        _ window: Size,
        _ part: Pose.Part,
        _ open: Place.Open? = nil,
    ) -> [Standing] {
        let room = Room.window(window)
        let start = Pose.resting(open, in: part == .page ? .column : .page)
        return Self.parts.map { Standing(room, start.with(part, $0)) }
    }

    @Test(arguments: windows, [Pose.Part.page, .sheet])
    func `nothing passes over something else`(window: Size, part: Pose.Part) {
        for open in [
            nil, Place.Open.hours(.week), .hours(.month), .hours(.year), .attendance(.week),
            .attendance(.month),
        ] {
            let shared = stands(window, part, open).enumerated()
                .compactMap { number, stand in stand.shared.map { "\(number): \($0)" } }
            #expect(shared.isEmpty)
        }
    }

    @Test(arguments: windows, [Pose.Part.page, .sheet])
    func `no row and no frame reaches into the strip`(window: Size, part: Pose.Part) {
        let room = Room.window(window)
        let start = Pose.resting(.hours(.year), in: part == .page ? .column : .page)
        for pose in Self.parts.map({ start.with(part, $0) }) {
            let (heights, frame) = (room.heights(pose), room.frames(pose).first?.block)
            #expect(heights.year.bottom <= heights.strip + 1e-9)
            #expect(heights.month.bottom <= heights.strip + 1e-9)
            #expect((frame?.bottom ?? 0) < heights.strip + 0.51)
        }
    }

    @Test(arguments: windows)
    func `from a column to a sheet at once nothing jumps, whatever is open`(window: Size) {
        let room = Room.window(window)
        for open in [nil, Place.Open.attendance(.week), .attendance(.month), .hours(.month)] {
            // The sheet begins later than the page and is still on its way when that stands.
            let start = Pose.resting(open)
            let stands = Self.parts.map { part in
                let (page, sheet) = (min(part * 1.4, 1), part)
                return Standing(room, start.with(.page, page).with(.sheet, sheet))
            }
            let jumps = zip(stands, stands.dropFirst())
                .compactMap { $0.jump(to: $1, most: window.width / 20) }
            #expect(jumps.isEmpty, "\(open.debugDescription)")
        }
    }

    @Test(arguments: windows, [Pose.Part.page, .sheet])
    func `nothing jumps, whatever is open`(window: Size, part: Pose.Part) {
        for open in [nil, Place.Open.hours(.month), .attendance(.week), .hours(.year)] {
            let stands = stands(window, part, open)
            let jumps = zip(stands, stands.dropFirst()).enumerated()
                .compactMap { number, pair in
                    pair.0.jump(to: pair.1, most: window.width / 20).map { "\(number): \($0)" }
                }
            #expect(jumps.isEmpty, "\(open.debugDescription)")
        }
    }

    @Test
    func `the month and the small texts wait until what goes has its place`() {
        let (room, page) = (Room.window(1_120), Pose.resting(in: .page))
        let months = [0, 0.15, 0.3, 0.6, 0.775, 0.95, 1]
            .map { room.heights(page.with(.sheet, $0)).month.seen }
        #expect(zip(months, [1, 0.5, 0, 0, 0.5, 1, 1]).allSatisfy { abs($0 - $1) < 1e-9 })
        let steps = [0, 0.1, 0.2, 0.85, 0.925, 1]
        for start in [Pose.resting().with(.page, 0), page] {
            let way = start.page == 0 ? Pose.Part.page : .sheet
            let notes = steps.map { room.heights(start.with(way, $0)).notes }
            #expect(zip(notes, [1, 0.5, 0, 0, 0.5, 1]).allSatisfy { abs($0 - $1) < 1e-9 })
        }
    }
}
