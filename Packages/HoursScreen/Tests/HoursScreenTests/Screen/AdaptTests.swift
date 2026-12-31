import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// How the screen follows the edge of its window.
struct AdaptTests {
    /// Returns a screen in a window with a height of 720.
    private func screen(_ width: Double) -> Screen {
        var screen = Screen.on()
        screen.adapt(to: .unknown, at: start)
        screen.adapt(to: .window(width), at: start)
        return screen
    }

    @Test(arguments: [440.0, 756, 1_120])
    func `the first size of a window is there at once`(width: Double) {
        let screen = screen(width)
        #expect(screen.restsFrom(at: start) <= start)
        #expect(screen.pose(at: start) == Pose(at: screen.place, in: screen.room.arrangement))
    }

    @Test(arguments: [(756.0, Pose.Part.page), (1_120, .sheet)])
    func `another arrangement comes by a spring and can turn round`(
        width: Double,
        part: Pose.Part,
    ) {
        var screen = screen(part == .page ? 440 : 756)
        screen.adapt(to: .window(width), at: start)
        let parts = stride(from: 0, through: 0.61, by: frame)
            .map { screen.pose(at: start + $0)[part] }
        #expect(parts.first == 0 && zip(parts, parts.dropFirst()).allSatisfy { $0 < $1 })
        #expect((0.9..<1).contains(parts.last ?? 0))
        let before = screen.pose(at: start + 0.2)
        screen.adapt(to: .window(part == .page ? 440 : 756), at: start + 0.2)
        // It goes on from where it is, without a jump, and comes back.
        #expect(abs(screen.pose(at: start + 0.2)[part] - before[part]) < 1e-9)
        #expect(screen.pose(at: start + 3)[part] == 0 && screen.restsFrom(at: start) < start + 3)
    }

    @Test
    func `an edge that is held near a limit changes nothing`() {
        var screen = screen(1_040)
        for width in [1_039.0, 1_024, 1_038, 1_025] {
            screen.adapt(to: .window(width), at: start)
            #expect(screen.room.arrangement == .sheet && screen.restsFrom(at: start) <= start)
        }
        screen.adapt(to: .window(1_023), at: start)
        #expect(screen.room.arrangement == .page)
        screen.adapt(to: .window(1_039), at: start)
        #expect(screen.room.arrangement == .page)
    }

    @Test(arguments: [
        nil, Place.Open.hours(.week), .hours(.month), .hours(.year), .attendance(.week),
        .remaining, .others(.week), .other(CalendarID("Training"), .month),
    ])
    func `[SR-2c61623dd3eb/AK-csr7] [SR-2c61623dd3eb/AK-bzn7] what is open stays, and the week`(
        open: Place.Open?
    ) {
        var screen = screen(440)
        screen.take(.visit(week: 1_300), at: start)
        if let open { screen.take(.tap(open), at: start) }
        let (place, last) = (screen.place, screen.pose(at: start + 5))
        for width in [756.0, 1_120, 700, 440] {
            screen.adapt(to: .window(width), at: start + 5)
            #expect(screen.place == place)
            // On the strip nothing changes, on the way as at rest.
            for seconds in [5, 5.3, 8] {
                let pose = screen.pose(at: start + seconds)
                #expect([pose.week, pose.zoom, pose.share] == [last.week, last.zoom, last.share])
            }
        }
        #expect(screen.pose(at: start + 8) == last)
    }

    @Test
    func `the events of a day and a finger do not come along into a wide window`() {
        var screen = screen(440)
        screen.take(.tap(.hours(.week)), at: start)
        screen.take(.day(screen.today), at: start)
        screen.drag(.begins(.down), at: start + 3)
        screen.adapt(to: .window(756), at: start + 3)
        #expect(screen.place.shownDay == nil && screen.place.open == .hours(.week))
        screen.drag(.moves(-300), at: start + 3)
        screen.adapt(to: .window(440), at: start + 3)
        #expect(screen.pose(at: start + 6).opening == 1)
    }

    @Test
    func `[SR-29bf303a5f31/AK-st83] with less motion another arrangement is there at once`() {
        var screen = screen(440)
        screen.reducesMotion = true
        screen.adapt(to: .window(1_120), at: start)
        #expect(screen.pose(at: start).sheet == 1 && screen.restsFrom(at: start) <= start)
    }

    @Test
    func `a phone stays a phone however wide it is`() {
        var screen = Screen.on()
        screen.adapt(to: Room(size: Size(width: 1_200, height: 700)), at: start)
        #expect(screen.room.arrangement == .column && screen.pose(at: start).page == 0)
    }
}
