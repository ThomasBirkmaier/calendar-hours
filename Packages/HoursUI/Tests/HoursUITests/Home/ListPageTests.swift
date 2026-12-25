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
            return try #require(try test.figures().others).all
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
    func `the pages show every calendar once, and then the first ones again`() throws {
        let names = try #require(try test.figures().others).all.map(\.name)
        #expect(names.count == 4)
        for (number, name) in (names + names).enumerated() {
            #expect(try page(number, in: 2) == [name, "1: +3"])
        }
        #expect(try page(0, in: 3) == [names[0], names[1], "2: +2"])
        #expect(try page(1, in: 3) == [names[2], names[3], "2: +2"])
        #expect(try page(2, in: 3) == page(0, in: 3))
        // Where all have a place there is one page, however many have been turned elsewhere.
        #expect(try page(3, in: 4) == names && page(3, in: 6) == names)
    }

    @Test
    func `an exploring finger finds the calendars of the page that is seen`() throws {
        test.finish(.tap(.others(.week)))
        #expect(test.measures.cells.count == 2)
        #expect(try found == [0, nil, nil, nil])
        test.session.turnList()
        #expect(try found == [nil, 0, nil, nil])
        let boxes = test.stops().filter { $0.element.tap?.isOfOthers == true }.map(\.box)
        #expect(boxes.count == 5 && Set(boxes.map(\.debugDescription)).count == 5)
    }

    @Test
    func `the page stays from week to week and below one calendar`() throws {
        test.adapt(reducesMotion: true)
        test.finish(.tap(.others(.week)))
        test.session.turnList()
        test.finish(.move(1))
        #expect(test.session.listPage == 1)
        let garden = try #require(try test.figures().others?.all.last)
        test.finish(garden.step)
        test.finish(.back)
        #expect(test.session.screen.place.open == .others(.week))
        #expect(test.session.listPage == 1)
    }

    @Test
    func `the list opens with its first page`() {
        for opening in [Step.tap(.others(.week)), .tap(.others(.month))] {
            test.finish(.tap(.others(.week)))
            test.session.turnList()
            test.finish(.tap(.hours(.month)))
            test.finish(opening)
            #expect(test.session.listPage == 0)
            test.finish(.back)
        }
    }

    @Test
    func `a year without other calendars keeps what closes the list`() throws {
        test.finish(.tap(.others(.week)))
        test.finish(.move(52))
        #expect(try test.figures().others == nil)
        #expect(!test.stops().isEmpty)
        let drawing = Drawing(of: try test.homeView(), on: .white, width: 440, height: 560)
        let (left, foot) = (test.measures.columns.left, test.measures.heights.calendars)
        let name = CGRect(x: left, y: foot - 11, width: 40, height: 11)
        #expect(drawing.isPainted(in: name))
        // The sign ends within the length of a name.
        #expect(drawing.isPainted(in: CGRect(x: left + 40, y: foot - 9, width: 60, height: 8)))
    }
}
