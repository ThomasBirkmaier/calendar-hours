import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("The day whose events are open")
struct OpenDayTests {
    @Test
    func `a day is open only from one touch of its row to the next`() async throws {
        let test = try await TestSession.opened()
        #expect(try test.openDay() == nil)
        test.finish(.tap(.hours(.week)))
        #expect(try test.openDay() == nil)
        test.finish(.tap(.hours(.week)))
        #expect(try test.openDay() == nil)
        try test.touch(.tuesday)
        #expect(try test.openDay()?.row.id == .january(12))
        try test.touch(.friday)
        #expect(try test.openDay()?.place.id == .january(15))
        try test.touch(.friday)
        #expect(try test.openDay() == nil)
    }

    @Test
    func `the sheet has room for all events, or for as many as fit`() async throws {
        let few = try await TestSession.office("Review", and: 2)
        try few.touch(.wednesday)
        let day = try #require(try few.openDay())
        #expect(!day.goesOn && day.lines.count == 2)
        #expect(day.lines.reduce(0) { $0 + day.height(of: $1) } == day.sheet.events.height)
        let many = try await TestSession.office("Review", and: 14)
        try many.touch(.wednesday)
        #expect(try #require(try many.openDay()).goesOn)
    }

    // The sums of the heights differ in their last digits in some of these sizes. The sheet of a
    // Monday has the most room.
    @Test(arguments: [16.0, 17, 19, 20, 21])
    func `no event dissolves when all of them have room`(body: Double) async throws {
        let scale = body / 17
        let long = "Preparation of the review with all four teams"
        let test = try await TestSession.office(["Review", "Review", long, long], daysLater: -2)
        let room = Room(size: Size(width: 440, height: 860), text: scale, density: 2)
        test.session.adapt(to: room, reducesMotion: false)
        test.rest()
        try test.touch(.monday)
        let measures = test.session.measures(at: test.clock.now, density: 2)
        let open = try #require(
            test.session.openDay(of: try test.figures(), in: try test.drawing(), measures)
        )
        #expect(open.lines.map(\.lines) == [1, 1, 2, 2] && !open.goesOn)
    }

    @Test
    func `a Saturday with work has a sheet like every other day`() async throws {
        let test = try await TestSession.office(["Review"], daysLater: 3)
        #expect(try test.drawing().rows.count == 6)
        try test.touch(.saturday)
        let day = try #require(try test.openDay())
        #expect(day.lines.map(\.text.title) == ["Review"])
        #expect(CGRect(day.sheet.events).maxY <= day.place.box.top)
    }

    @Test(arguments: [Weekday.monday, .tuesday, .wednesday, .thursday, .friday])
    func `while a finger closes the week, the sheet goes before its row moves`(
        day: Weekday
    ) async throws {
        let test = try await TestSession.opened()
        try test.touch(day)
        let rest = try #require(try test.openDay())
        test.session.drag(.begins(.down))
        var isThere: [Bool] = []
        for way in stride(from: 0.0, through: 160, by: 4) {
            test.session.drag(.moves(-way))
            let open = try test.openDay()
            #expect(open == nil || open?.sheet == rest.sheet)
            isThere.append(open != nil)
        }
        #expect(isThere.first == true && isThere.last == false)
        // It stays with the finger that comes back.
        test.session.drag(.moves(0))
        test.session.drag(.ends(speed: 0))
        test.rest()
        #expect(try test.openDay() == rest)
    }

    @Test(arguments: [2.0, 3])
    func `the outline lies on whole pixels, in the place of the lines between the days`(
        density: Double
    ) async throws {
        let test = try await TestSession.opened()
        try test.touch(.thursday)
        let measures = test.session.measures(at: test.clock.now, density: density)
        let open = try #require(
            test.session.openDay(of: try test.figures(), in: try test.drawing(), measures)
        )
        for edge in [open.outline.minY, open.outline.maxY, open.origin.minY, open.outline.minX] {
            #expect(abs((edge * density).rounded() - edge * density) < 0.001)
        }
        #expect(open.outline.maxY == open.origin.maxY && open.outline.minX == open.origin.minX)
        let foot = CGRect(open.place.box).maxY
        let line = measures.grid.width(LineWidth.hair)
        #expect(open.outline.maxY - line == measures.grid.edge(around: foot, width: line))
    }

    @Test
    func `a second line of a title is lower than a second event`() async throws {
        let title = "Preparation of the quarterly review with everybody from the four teams"
        let test = try await TestSession.office(title, and: 2)
        try test.touch(.wednesday)
        let day = try #require(try test.openDay())
        #expect(day.lines.map(\.lines) == [2, 1])
        #expect(day.lines.map(day.height) == [21 + 16, 21])
    }

    // In these heights a row lies a tiny part of a point below the sheet that it only touches, or
    // less than the line between two days.
    @Test(arguments: [700, 721, 733, 742, 745, 757, 769, 781, 798, 811, 823, 835, 847, 860.0])
    func `a day goes as a whole when the sheet comes to its events, but not for its air alone`(
        height: Double
    ) async throws {
        let test = try TestSession()
        await test.follow()
        let room = Room(size: Size(width: 440, height: height), text: 1, density: 2)
        test.session.adapt(to: room, reducesMotion: false)
        test.rest()
        test.finish(.tap(.hours(.week)))
        let rows = try test.drawing().rows
        let times = test.measures.boxOfTimes(above: rows[0])
        for day in [Weekday.monday, .tuesday, .wednesday, .thursday, .friday] {
            try test.touch(day)
            let open = try #require(try test.openDay())
            let frame = CGRect(open.sheet.frame)
            for row in rows where row.id != open.row.id {
                let shared = CGRect(row.box).intersection(frame).height
                let events = CGRect(row.box).insetBy(dx: 0, dy: (row.box.height - row.block) / 2)
                let isClose = events.insetBy(dx: 0, dy: -4).intersection(frame).height > 0
                #expect(open.hides(row) == (isClose && shared > 1))
            }
            #expect(!open.hides(open.place))
            let coversTimes = times.intersection(frame).height > 1
            #expect(open.covered.contains { $0.id == nil } == coversTimes)
            try test.touch(day)
        }
    }

    @Test
    func `the lines between the days go with a day that is covered`() async throws {
        let test = try await TestSession.opened()
        try test.touch(.tuesday)
        let open = try #require(try test.openDay())
        #expect(open.covered.map(\.id) == [.january(13), .january(14)])
        let row = try #require(try test.drawing().rows.first { $0.id == .january(13) })
        #expect(open.covered.first?.box == CGRect(row.box).insetBy(dx: 0, dy: -1))
    }

    @Test
    func `the frame of VoiceOver is at the row and then at each event`() async throws {
        let test = try await TestSession.office("Review", and: 14)
        try test.touch(.wednesday)
        let day = try #require(try test.openDay())
        let events = CGRect(day.sheet.events)
        #expect(day.box(ofText: 0) == CGRect(day.place.box))
        #expect(day.box(ofText: 1).minY == events.minY && day.box(ofText: 1).height == 21)
        #expect(day.box(ofText: 2).minY == events.minY + 21)
        // What has to be scrolled there has the end of the sheet.
        #expect(day.box(ofText: 14).maxY == events.maxY && day.box(ofText: 14).height == 21)
        #expect(day.box(ofText: 15) == CGRect(day.place.box))
    }
}
