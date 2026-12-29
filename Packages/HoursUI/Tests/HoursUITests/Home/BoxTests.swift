import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("Where a finger opens a figure")
struct BoxTests {
    private static let subjects = [Period.Unit.week, .month, .year]
        .flatMap { [SpokenHome.Element.Subject.hours($0), .onSite($0)] }

    @Test
    func `the boxes leave no gap between the figures`() async throws {
        let test = try TestSession()
        await test.follow()
        let boxes = try test.boxes()
        #expect(boxes.map(\.id) == Self.subjects)
        #expect(boxes.allSatisfy { $0.box.height >= 44 && $0.box.width >= 44 })
        for column in [stride(from: 0, to: 6, by: 2), stride(from: 1, to: 6, by: 2)] {
            let rows = column.map { boxes[$0].box }
            #expect(zip(rows, rows.dropFirst()).allSatisfy { $0.maxY == $1.minY })
        }
        #expect(boxes[0].box.maxX == boxes[1].box.minX)
    }

    @Test
    func `without days on site the hours have the whole width`() async throws {
        let test = try TestSession { $0.countDaysOnSite(false) }
        await test.follow()
        let figures = try test.figures()
        #expect(!figures.hasDaysOnSite && figures.onSite(beside: figures.month) == nil)
        let boxes = try test.boxes()
        #expect(boxes.map(\.id) == [Self.subjects[0], Self.subjects[2], Self.subjects[4]])
        #expect(boxes.allSatisfy { $0.box.minX == 8 && $0.box.maxX == 432 })
    }

    @Test
    func `a missing calendar takes the days on site away and leaves room for its word`()
        async throws
    {
        let test = try TestSession { settings in
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await test.follow()
        let figures = try test.figures()
        // The person uses days on site, but nothing can be said about them now.
        #expect(figures.week.onSite != nil && !figures.hasDaysOnSite)
        let measures = test.measures
        let boxes = try test.boxes()
        #expect(boxes.count == 3)
        #expect(abs(boxes[0].box.maxY - (measures.heights.line + 14)) < 0.001)
        #expect(boxes[0].box.maxY < boxes[1].box.minY)
    }

    @Test
    func `with the week open its box ends above the days`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let measures = test.measures
        let boxes = try test.boxes()
        #expect(abs(boxes[0].box.maxY - (measures.heights.figure + 15 + 16)) < 0.001)
        // Each day has a row of its own, one below the other and above the row of the month.
        let days = boxes.dropFirst(6)
        let known = try #require(try test.figures().week.days.content)
        #expect(days.map(\.step) == known.map(\.step) && days.count == 5)
        #expect(days.map(\.id) == known.map { .day($0.id) })
        #expect(days.allSatisfy { $0.box.minX == 8 && $0.box.maxX == 432 })
        #expect(zip(days, days.dropFirst()).allSatisfy { abs($0.box.maxY - $1.box.minY) < 0.001 })
        let first = try #require(days.first)
        let last = try #require(days.last)
        #expect(first.box.minY >= boxes[0].box.maxY && last.box.maxY <= measures.heights.month.top)
        // The times of day begin where it ends.
        let row = try #require(try test.drawing().rows.first)
        #expect(measures.boxOfTimes(above: row).minY == boxes[0].box.maxY)
    }

    @Test
    func `a week that closes takes a tap as if it were closed`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        test.session.take(.tap(.hours(.week)))
        for _ in 0..<20 {
            test.clock.go(on: 0.04)
            let boxes = try test.boxes()
            #expect(boxes.map(\.id) == Self.subjects)
            #expect(abs(boxes[0].box.maxY - test.measures.heights.month.top) < 0.001)
        }
    }

    @Test
    func `no day takes a finger before it lies in its row`() async throws {
        let test = try TestSession()
        await test.follow()
        test.session.take(.tap(.hours(.week)))
        for _ in 0..<20 {
            test.clock.go(on: 0.04)
            let days = try test.boxes().dropFirst(Self.subjects.count).map(\.box)
            #expect(zip(days, days.dropFirst()).allSatisfy { $0.maxY <= $1.minY + 0.001 })
        }
        #expect(try test.boxes().count == Self.subjects.count + 5)
    }

    @Test
    func `no day of a week that passes takes a finger`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        for _ in 0..<8 { test.finish(.move(-1)) }
        test.session.take(.today)
        let goal = Period(.week, containing: .wednesday).days
        var passed = 0
        for _ in 0..<40 {
            test.clock.go(on: 0.025)
            let days = test.session.days(in: try test.drawing())
            #expect(days.allSatisfy { goal.contains($0.id) })
            passed += days.isEmpty ? 1 : 0
        }
        #expect(passed > 5 && passed < 40)
    }

    @Test
    func `a tap on a day asks for its events`() async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.week)))
        let day = try #require(try test.boxes().last)
        test.finish(day.step)
        #expect(test.session.screen.place.shownDay == .january(15))
    }
}
