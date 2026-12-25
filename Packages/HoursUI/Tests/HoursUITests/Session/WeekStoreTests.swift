import HoursCore
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The picture of the weeks around the cursor")
struct WeekStoreTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    @Test
    func `a week far away has its days as soon as it is under the cursor`() async throws {
        await test.follow()
        test.finish(.tap(.hours(.week)))
        #expect(try test.drawing().rows.count == 5)
        for _ in 0..<20 { test.finish(.move(-1)) }
        #expect(try test.drawing().rows.map(\.id) == Array(test.days.prefix(5)))
        #expect(try test.drawing().marks.isEmpty == false)
    }

    @Test(arguments: [1, -1])
    func `on its way the strip always finds both weeks`(direction: Int) async {
        await test.follow()
        let session = test.session
        let present = Weeks.number(of: .wednesday)
        let known = (present - 60)...(present + 20)
        let times = known.compactMap { number in
            WeekTimes(Weeks.week(number), session.facts, session.formats).map { (number, $0) }
        }
        let all = WeekPicture(
            Dictionary(uniqueKeysWithValues: times),
            above: session.picture,
            formats: session.formats,
        )
        var pose = session.screen.pose(at: test.clock.now)
        let store = WeekStore(session.facts, above: session.picture, formats: session.formats)
        for step in 0..<40 {
            pose.week = Double(present - 20 + (step - 20) * direction) + 0.4
            let marks = [store.picture(at: pose.week), all]
                .map { picture in
                    picture.drawing(pose, in: session.screen.room, nil) { text, _ in
                        Double(text.count * 7)
                    }
                    .marks
                }
            #expect(marks[0] == marks[1] && !marks[1].isEmpty, "week \(pose.week)")
        }
    }

    @Test
    func `a new reading takes the place of the old one`() async throws {
        let source = OfficeSource()
        let office = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await office.follow { !$0.picture.columns.isEmpty }
        office.finish(.tap(.hours(.week)))
        let empty = try office.drawing().marks
        let clock = office.clock
        source.createEvent(at: clock.now, isReported: true)
        await office.until { $0.figures(at: clock.now)?.week.isEmpty == false }
        #expect(try office.drawing().marks != empty)
    }
}
