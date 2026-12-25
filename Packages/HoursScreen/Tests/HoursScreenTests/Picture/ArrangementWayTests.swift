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
        for open in [nil, Place.Open.hours(.week)] {
            let shared = stands(window, part, open).enumerated()
                .compactMap { number, stand in stand.shared.map { "\(number): \($0)" } }
            #expect(shared.isEmpty)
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
}
