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

    /// Creates the picture of all weeks around today from what a session holds.
    private static func whole(of session: Session) -> WeekPicture {
        let present = Weeks.number(of: .wednesday)
        let times = ((present - 60)...(present + 20))
            .compactMap { number in
                WeekTimes(Weeks.week(number), session.facts, session.formats)
                    .map { (number, $0) }
            }
        return WeekPicture(
            Dictionary(uniqueKeysWithValues: times),
            above: session.picture,
            formats: session.formats,
        )
    }

    /// Returns the marks of a picture at a pose, with a rough width for each text.
    private static func marks(_ picture: WeekPicture, _ pose: Pose, of session: Session) -> [Mark] {
        picture
            .drawing(pose, in: session.screen.room, nil) { text, _ in Double(text.count * 7) }
            .marks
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
        let all = Self.whole(of: session)
        var pose = session.screen.pose(at: test.clock.now)
        let store = WeekStore(session.facts, above: session.picture, formats: session.formats)
        for step in 0..<40 {
            pose.week = Double(present - 20 + (step - 20) * direction) + 0.4
            let marks = [store.picture(at: pose.week), all]
                .map { Self.marks($0, pose, of: session) }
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
        // The strip that belongs to the reading is there as well, with its scale and its today.
        let session = office.session
        var pose = session.screen.pose(at: clock.now)
        for opening in [0, 1.0] {
            pose.opening = opening
            let kept = Self.marks(session.weeks.picture(at: pose.week), pose, of: session)
            #expect(kept == Self.marks(Self.whole(of: session), pose, of: session))
        }
    }

    @Test
    func `after midnight another day is today`() async throws {
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let red = {
            try test.drawing().rows.filter { $0.number.tone == .now }.map(\.id)
        }
        #expect(try red() == [.wednesday])
        test.clock.go(on: 24 * 3_600)
        test.reportNewDay()
        await test.until { $0.screen.today == .january(14) }
        #expect(try red() == [.january(14)])
    }
}
