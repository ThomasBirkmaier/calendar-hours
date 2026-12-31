import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The pages of the list of all calendars")
struct ListPageTests {
    private let test: TestSession

    /// The place in the list at which each calendar with a box of its own is found.
    private var found: [Int?] {
        get throws {
            let cells = test.measures.cells.indices.map(test.measures.boxOfCell)
            return try #require(try test.figures().others).listed
                .map { figure in
                    let stop = test.stops().first { $0.element.tap == .step(figure.step) }
                    return cells.firstIndex { $0 == stop?.box }
                }
        }
    }

    init() async throws {
        test = try TestSession()
        await test.follow()
        // On this screen the list has a single row.
        test.session.adapt(
            to: Room(size: Size(width: 440, height: 560)),
            reducesMotion: false,
        )
        test.rest()
    }

    /// Returns what stands on a page.
    private func page(_ number: Int, in places: Int) throws -> [String] {
        let others = try #require(try test.figures().others)
        return CalendarCell.page(number, of: others, in: places)
            .map { cell in
                switch cell.content {
                case .calendar(let figure): figure.name
                case .more(let count): "\(cell.id.place): \(count)"
                }
            }
    }

    @Test
    func `the pages show the work and every calendar once, and then the first ones again`() throws {
        let names = try #require(try test.figures().others).listed.map(\.name)
        #expect(names.count == 5 && names[0] == "Work")
        for (number, name) in (names + names).enumerated() {
            #expect(try page(number, in: 2) == [name, "1: +4"])
        }
        #expect(try page(0, in: 3) == [names[0], names[1], "2: +3"])
        #expect(try page(1, in: 3) == [names[2], names[3], "2: +3"])
        #expect(try page(2, in: 3) == [names[4], "2: +4"])
        #expect(try page(3, in: 3) == page(0, in: 3))
        // Where all have a place there is one page, however many have been turned elsewhere.
        #expect(try page(3, in: 5) == names && page(3, in: 6) == names)
    }

    @Test
    func `a place keeps its cell from page to page, but never turns into the way to the next one`()
        throws
    {
        let others = try #require(try test.figures().others)
        let names = { CalendarCell.page($0, of: others, in: $1).map(\.id) }
        #expect(names(0, 2) == names(1, 2))
        #expect(names(0, 4).prefix(2) == names(0, 3).prefix(2))
        #expect(!names(0, 4).contains { names(0, 3).last == $0 })
    }

    @Test
    func `the list shows the page that a tap has asked for`() throws {
        test.finish(.tap(.others(.week)))
        let others = try #require(try test.figures().others)
        var turns = 0
        var steps: [Step] = []
        func list() -> OthersList {
            OthersList(others: others, isShown: true, stage: .list, measures: test.measures) {
                turns += 1
                test.session.turnList()
            } take: { step in
                steps.append(step)
            }
        }
        let whole = CGRect(x: 0, y: 0, width: 440, height: 560)
        func pixels() -> [UInt8] {
            Drawing(of: Board { list() }, on: .white, width: 440, height: 560).contents(of: whole)
        }
        let first = pixels()
        let cells = CalendarCell.page(0, of: others, in: 2)
        list().press(try #require(cells.first))
        #expect(steps == [others.listed[0].step] && turns == 0)
        for number in 1...5 {
            list().press(try #require(cells.last))
            #expect(turns == number && (pixels() == first) == (number == 5))
        }
    }

    @Test
    func `an exploring finger finds the calendars of the page that is seen`() throws {
        test.finish(.tap(.others(.week)))
        #expect(test.measures.cells.count == 2)
        #expect(try found == [0, nil, nil, nil, nil])
        test.session.turnList()
        #expect(try found == [nil, 0, nil, nil, nil])
        let boxes = test.stops().filter { $0.element.tap?.isOfOthers == true }.map(\.box)
        #expect(boxes.count == 6 && Set(boxes.map(\.debugDescription)).count == 6)
    }

    @Test
    func `the page stays from week to week and below one calendar`() throws {
        test.adapt(reducesMotion: true)
        test.finish(.tap(.others(.week)))
        test.session.turnList()
        test.finish(.move(1))
        #expect(test.session.screen.listPage == 1)
        let garden = try #require(try test.figures().others?.all.last)
        test.finish(garden.step)
        test.finish(.back)
        #expect(test.session.screen.place.open == .others(.week))
        #expect(test.session.screen.listPage == 1)
    }

    @Test
    func `the page is there again once the settings have closed above the list`() {
        test.finish(.tap(.others(.week)))
        test.session.turnList()
        test.finish(.tap(.settings(nil)))
        test.finish(.tap(.settings(nil)))
        #expect(test.session.screen.open?.unitOfList == .week && test.session.screen.listPage == 1)
    }

    @Test
    func `the list opens with its first page`() {
        for opening in [Step.tap(.others(.week)), .tap(.others(.month))] {
            test.finish(.tap(.others(.week)))
            test.session.turnList()
            // Another length of time keeps the page, because the calendars keep their order.
            test.finish(.tap(.hours(.month)))
            #expect(test.session.screen.listPage == 1)
            test.finish(.close)
            test.finish(opening)
            #expect(test.session.screen.listPage == 0)
            test.finish(.close)
        }
    }

    @Test
    func `a year without other calendars keeps what closes the list`() throws {
        test.finish(.tap(.others(.week)))
        test.finish(.move(52))
        let others = try #require(try test.figures().others)
        #expect(others.all.isEmpty)
        // The work is always there.
        #expect((1...2).allSatisfy { CalendarCell.page(3, of: others, in: $0).count == 1 })
        #expect(CalendarCell.page(3, of: others, in: 2).first?.source == .work)
        #expect(test.stops().contains { $0.element.spoken == "Close the list" })
        let home = try test.homeView()
        let drawing = Drawing(of: home, on: .white, width: 440, height: 560)
        let (left, foot) = (test.measures.columns.left, test.measures.heights.calendars)
        #expect(drawing.isPainted(in: CGRect(x: left, y: foot - 11, width: 40, height: 11)))
        let right = test.measures.columns.right
        #expect(drawing.isPainted(in: CGRect(x: right - 11, y: foot - 11, width: 12, height: 12)))
    }
}
