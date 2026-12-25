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
        let test = try TestSession()
        await test.follow()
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
    @Test(arguments: [700, 721, 742, 798, 860.0])
    func `what the sheet covers in part goes as a whole, but nothing that only touches it`(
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
                let shared = CGRect(row.box).intersection(frame)
                #expect(open.hides(row) == (shared.height > 1))
            }
            #expect(!open.hides(open.place))
            let coversTimes = times.intersection(frame).height > 1
            #expect(open.covered.contains { $0.id == nil } == coversTimes)
            try test.touch(day)
        }
    }

    @Test
    func `the lines between the days go with a day that is covered`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        try test.touch(.tuesday)
        let open = try #require(try test.openDay())
        #expect(open.covered.map(\.id) == [.january(13), .january(14), .january(15)])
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
