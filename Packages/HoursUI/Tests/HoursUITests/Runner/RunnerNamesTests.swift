import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The names of the months at the glass")
struct RunnerNamesTests {
    @Test
    func `the names of all months that meet the glass are found`() async throws {
        let test = try TestSession()
        await test.follow()
        test.rest()
        let session = test.session
        var pose = session.screen.pose(at: test.clock.now)
        // The first week of the month, whose name begins in the glass.
        pose.week -= 1
        let scale = StripScale(
            pose,
            in: session.screen.room.strip(pose),
            on: session.screen.room.pixels,
        )
        let runner = session.picture.runner(on: scale)
        let names = runner.names(among: session.picture.marks(on: scale))
        let texts = names.compactMap { mark in
            if case .label(let label) = mark.form { label.texts.first } else { nil }
        }
        // The room of December ends just inside the glass, and no date is among them.
        #expect(texts == ["December", "January"])
    }

    @Test
    func `a year has names that the glass does not reach`() async throws {
        let test = try TestSession()
        await test.follow()
        test.rest()
        let session = test.session
        var pose = session.screen.pose(at: test.clock.now)
        pose.zoom = Pose.zooms.upperBound
        pose.grasp = 1
        let scale = StripScale(
            pose,
            in: session.screen.room.strip(pose),
            on: session.screen.room.pixels,
        )
        let runner = session.picture.runner(on: scale)
        let marks = session.picture.marks(on: scale)
        let tops = marks.compactMap { mark in
            if case .label(let label) = mark.form { label.room.top } else { nil }
        }
        #expect(tops.count >= 12 && tops.allSatisfy { $0 > runner.box.bottom })
        #expect(runner.names(among: marks).isEmpty)
    }
}
