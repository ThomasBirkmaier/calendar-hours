import HoursCore
import HoursDevice
import Testing

@testable import HoursScreen
@testable import HoursUI

@MainActor
@Suite("The week above the strip in the session", .timeLimit(.minutes(1)))
struct SessionWeekTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Returns where the line at the time that it is stands, or nil when there is none.
    private func placeOfNow() throws -> Double? {
        for mark in try test.drawing().marks where mark.tone == .now {
            guard case .line(let line) = mark.form, line.start.left == line.end.left else {
                continue
            }
            return line.start.left
        }
        return nil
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

    @Test
    func `a new reading takes the place of the old one`() async throws {
        let source = OfficeSource()
        let office = try TestSession(source: source) { OfficeSource.choose(in: &$0) }
        await office.follow { !$0.picture.isEmpty }
        office.finish(.tap(.hours(.week)))
        let empty = try office.drawing().marks
        let clock = office.clock
        source.createEvent(at: clock.now, isReported: true)
        await office.until { ($0.figures(at: clock.now)?.week.hours.actualNumber ?? 0) > 0 }
        #expect(try office.drawing().marks != empty)
        // The hours of the week and its days come from the same strip.
        let session = office.session
        let pose = session.screen.pose(at: clock.now)
        let above = WeekPicture(above: session.picture)
            .telling(session.model.time)
            .drawing(
                pose,
                in: session.screen.room,
                nil,
                reading: nil,
                width: session.widths.width(of:in:),
            )
        #expect(try office.drawing().marks == above.marks)
    }

    @Test
    func `[SR-f782e2/AK-qccx] the line at the time that it is goes on with the time`() async throws
    {
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let first = try #require(try placeOfNow())
        test.clock.go(on: 3_600)
        test.session.model.refresh()
        #expect(try #require(try placeOfNow()) > first)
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
