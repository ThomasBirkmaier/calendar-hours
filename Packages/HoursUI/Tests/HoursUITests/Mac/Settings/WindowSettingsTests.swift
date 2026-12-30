import CoreGraphics
import HoursCore
import HoursDevice
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The settings in the window of a Mac", .timeLimit(.minutes(1)))
struct WindowSettingsTests {
    private let test: TestSession

    private var session: Session { test.session }

    init() async throws {
        test = try TestSession()
        await test.follow()
        WideWindow.sheet.open(test)
    }

    @Test(arguments: WideWindow.allCases)
    func `a click on a figure asks what it is set by, and a second one closes the question`(
        window: WideWindow
    ) throws {
        window.open(test)
        test.finish(.tap(.settings(nil)))
        let boxes = try test.boxes()
        #expect(boxes.count == 6)
        for box in boxes {
            test.finish(box.step)
            #expect(test.page?.question != nil)
            let again = try #require(try test.boxes().first { $0.id == box.id })
            test.finish(again.step)
            #expect(session.screen.place.open == .settings(nil))
        }
    }

    @Test(arguments: WideWindow.allCases)
    func `figures that ask for the same stay apart`(window: WideWindow) throws {
        window.open(test)
        let figures = { test.stops().filter { $0.identifier != nil }.map(\.id) }
        let rest = figures()
        for question in [nil, Place.Question.calendars(.work), .goal] {
            test.finish(.tap(.settings(question)))
            let boxes = try test.boxes()
            #expect(Set(boxes.map(\.id)).count == boxes.count)
            #expect(Set(boxes.map(\.step)).count < boxes.count)
            let stops = test.stops()
            #expect(Set(stops.map(\.id)).count == stops.count)
            // The hours of the week have something to tap only now, but they are the same figure.
            #expect(figures() == rest && rest.count == 6)
            #expect(stops.allSatisfy { !$0.box.isEmpty })
            test.finish(.back)
            if question != nil { test.finish(.back) }
            #expect(!session.screen.place.isInSettings)
        }
    }

    @Test
    func `at the first start they propose what the app has found, and Start closes them`()
        async throws
    {
        let first = try TestSession(asFirstStart: ())
        WideWindow.sheet.open(first)
        await first.follow { $0.figures(at: $0.restsFrom)?.year.hours.actual.content != nil }
        first.rest()
        #expect(first.page?.introduction != nil && first.session.desk.shown.isProposal)
        // The first press only asks which holidays are off, as on a phone.
        try first.press(try #require(try first.figures().start))
        first.rest()
        #expect(first.session.screen.place.open == .settings(.titles(.holidays)))
        #expect(first.session.desk.shown.isProposal)
        try first.press(try #require(try first.figures().start))
        first.rest()
        #expect(first.page == nil && !first.session.desk.shown.isProposal)
        #expect(try first.figures().start == nil)
    }

    @Test
    func `a removed target comes back by the menu as long as the settings offer it`() throws {
        _ = try test.ask(.targets)
        try test.press(test.targets().addition)
        #expect(try test.targets().rows.count == 2 && session.desk.shown.undo == nil)
        try test.press(try #require(test.targets().rows.last?.removal))
        #expect(try test.targets().rows.count == 1)
        session.take(.target(try #require(session.desk.shown.undo)))
        #expect(try test.targets().rows.count == 2 && session.desk.shown.undo == nil)
    }

    @Test
    func `the menu brings nothing back while the settings are closed`() throws {
        let window = WindowState(clock: ContinuousClock())
        let items = UndoItems(session: session, window: window)
        _ = try test.ask(.targets)
        try test.press(test.targets().addition)
        try test.press(try #require(test.targets().rows.last?.removal))
        window.place = session.screen.place
        #expect(items.undo != nil)
        test.finish(.tap(.settings(nil)))
        window.place = session.screen.place
        #expect(items.undo == nil && session.desk.shown.undo != nil)
    }

    @Test
    func `in a narrow window the week gets a name in its line, like the month and the year`()
        throws
    {
        let size = Size(width: 440, height: 720)
        session.adapt(to: Room(size: size, hasTitleBar: true), reducesMotion: false)
        test.finish(.tap(.settings(nil)))
        let drawing = Drawing(of: try test.homeView(), on: .white, width: 440, height: 720)
        let measures = test.measures
        let rows = [measures.month, measures.year].map { $0.height(of: \.name) }
        for foot in [measures.footOfName] + rows {
            let name = CGRect(x: measures.columns.left, y: foot - 10, width: 40, height: 10)
            #expect(drawing.isPainted(in: name))
        }
    }
}
