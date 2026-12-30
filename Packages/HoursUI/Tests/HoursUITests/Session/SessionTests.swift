import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What the session does when time goes on", .timeLimit(.minutes(1)))
struct SessionTests {
    private static let thisWeek = Day.january(11)...Day.january(17)
    private static let nextWeek = Day.january(18)...Day.january(24)

    @Test
    func `the first figures are those of this week`() async throws {
        let test = try TestSession()
        #expect(!test.session.hasColumns)
        await test.follow { $0.hasColumns }
        #expect(test.days == Self.thisWeek)
    }

    @Test
    func `without access there are no figures, and an answer brings them`() async throws {
        let test = try TestSession(access: .undecided)
        await test.follow { $0.model.reading != nil }
        #expect(!test.session.hasColumns)
        try await test.session.model.requestAccess()
        await test.until { $0.hasColumns }
        #expect(test.session.model.moment.access == .granted)
    }

    @Test
    func `[SR-711d4f855784/AK-m2f3] the figures of another time zone go before the next reading`()
        async throws
    {
        let test = try TestSession()
        await test.follow()
        #expect(!test.isStripEmpty)
        test.clock.travel(to: .gmt)
        test.session.model.refresh()
        #expect(test.session.model.reading != nil)
        #expect(test.isStripEmpty)
    }

    @Test
    func `midnight changes only today while the person looks`() async throws {
        let test = try TestSession(on: .january(17))
        await test.follow()
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.1))
        test.session.pinch(.ends)
        let place = test.session.screen.place
        test.clock.go(to: .january(18), hour: 0)
        test.reportNewDay()
        await test.until { $0.screen.today == .january(18) }
        #expect(test.session.screen.place == place)
        #expect(place.unit == .year && place.day == .january(17))
    }

    @Test(arguments: [false, true])
    func `[SR-09f5de7985f6/AK-jg0z] another day starts in the current week`(
        isReported: Bool
    ) async throws {
        let test = try TestSession(on: .january(15))
        await test.follow()
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.1))
        test.session.pinch(.ends)
        test.session.comes(toFront: false)
        test.clock.go(to: .january(18), hour: 8)
        if isReported {
            test.reportNewDay()
            await test.until { $0.screen.today == .january(18) }
        }
        test.session.comes(toFront: true)
        #expect(test.session.screen.place.unit == .week)
        #expect(test.days == Self.nextWeek)
        #expect(test.session.strip.value == "This week, 18 to 24 January")
    }

    @Test
    func `the model reads what the strip frames`() async throws {
        let test = try TestSession()
        test.session.take(.move(-60))
        #expect(test.session.model.period.days.contains(test.session.screen.place.day))
        #expect(test.session.model.period.unit == .week)
        await test.follow()
        #expect(test.session.hasColumns)
    }

    @Test
    func `a step glides, and with less motion it is there at once`() throws {
        let test = try TestSession()
        let start = test.week
        test.session.take(.move(-1))
        #expect(test.session.isMoving)
        #expect(test.week == start)
        test.clock.go(on: 0.1)
        #expect(test.week < start && test.week > start - 1)
        test.rest()
        #expect(test.week == start - 1)

        test.adapt(reducesMotion: true)
        test.session.take(.today)
        #expect(!test.session.isMoving)
        #expect(test.week == start)
    }

    @Test
    func `the frames stop at rest, and the last one shows the end`() async throws {
        let test = try TestSession()
        let early = test.clock.now
        test.session.take(.move(1))
        #expect(test.session.moment(ofFrame: early - 1) == early)
        test.rest()
        await test.session.waitForRest()
        #expect(!test.session.isMoving)
        #expect(test.session.moment(ofFrame: early) == test.session.restsFrom)
    }

    @Test
    func `fingers that are still down hold nothing once the app has left the front`() throws {
        let test = try TestSession()
        test.session.pinch(.begins)
        test.session.pinch(.moves(0.3))
        test.session.comes(toFront: false)
        test.session.pinch(.moves(0.1))
        test.rest()
        #expect(test.session.screen.pose(at: test.clock.now).zoom == 0)

        test.session.drag(.begins(.down))
        test.session.drag(.moves(90))
        test.session.comes(toFront: false)
        test.session.drag(.moves(200))
        test.rest()
        #expect(test.session.screen.pose(at: test.clock.now).opening == 0)
    }

    @Test
    func `a clock that is set back stops the frames`() async throws {
        let test = try TestSession()
        let start = test.week
        test.session.take(.move(1))
        test.clock.go(on: -600)
        await test.session.waitForRest()
        #expect(!test.session.isMoving)
        #expect(test.week == start + 1)
    }

    @Test
    func `[SR-bd410cb69cdb/AK-m1hm] without an account the week is there`() async throws {
        let test = try TestSession(hasAccount: false)
        await test.follow()
        let figures = try test.figures()
        #expect(figures.week.hours.actual.content == "41.3")
        #expect(figures.notices.isEmpty && figures.opened == nil)
        #expect(test.session.missingAccess == nil)
    }
}
