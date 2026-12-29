import CoreGraphics
import Foundation
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The light on the picture beside the settings of a window", .timeLimit(.minutes(1)))
struct LightViewTests {
    private static let vacation = Place.Question.calendars(.vacation)

    private let test: TestSession

    private var session: Session { test.session }
    private var light: Light { session.light(at: test.clock.now, hasMoreContrast: false) }

    init() async throws {
        test = try TestSession()
        await test.follow()
        WideWindow.sheet.open(test)
        test.finish(.tap(.settings(nil)))
    }

    /// Returns how bright the darkest point of a figure is in a light, from 0 for black to 255.
    private func brightness(of box: CGRect, in light: Light) throws -> UInt8 {
        let size = WideWindow.sheet.box.size
        let drawing = Drawing(
            of: try test.homeView().environment(\.light, light),
            on: .white,
            width: Int(size.width),
            height: Int(size.height),
        )
        return try #require(drawing.contents(of: box).min())
    }

    @Test
    func `what reads a sentence leaves the light to the next one, and the open question wins`() {
        #expect(light == .full)
        session.read(.goal, by: .keys)
        session.read(Self.vacation, by: .figure)
        session.read(.calendars(.work), by: .sentence)
        test.rest()
        #expect(light[.hours] == 1 && light[.target] < 1)
        session.read(nil, by: .sentence)
        test.rest()
        #expect(light[.daysOff] == 1 && light[.hours] < 1)
        session.read(nil, by: .figure)
        test.rest()
        #expect(light[.goal] == 1 && light[.daysOff] < 1)
        let pointed = light[.hours]
        test.finish(.tap(.settings(.targets)))
        #expect(light[.target] == 1 && light[.goal] < 1 && light[.hours] < pointed)
        #expect(session.light(at: test.clock.now, hasMoreContrast: true)[.hours] > pointed)
        test.finish(.tap(.settings(nil)))
        #expect(light == .full)
    }

    @Test
    func `an answer lights the whole picture until the strip is back`() throws {
        test.finish(.tap(.settings(.targets)))
        #expect(light[.hours] < 1)
        try test.press(test.targets().addition)
        #expect(session.isMoving)
        test.clock.go(on: 1)
        #expect(light[.hours] > 0.95)
        test.rest()
        #expect(light[.hours] < 1)
    }

    @Test
    func `figures step back in the light, and the ones that are meant do not`() throws {
        let boxes = try test.boxes()
        let year = try #require(boxes.first { $0.id == .hours(.year) }).box
        let rate = try #require(boxes.first { $0.id == .onSite(.month) }).box
        session.read(.goal, by: .sentence)
        test.rest()
        #expect(try brightness(of: year, in: .full) < 60)
        #expect(try (100..<200).contains(brightness(of: year, in: light)))
        #expect(try brightness(of: rate, in: light) < 60)
    }

    @Test
    func `the sentence of the figure below the pointer stands out among the others`() throws {
        let page = try #require(test.page)
        let sentences = page.sentences.filter { $0.asks(.goal) }
        #expect(sentences.map(\.id) == [.goal])
        let steps = try test.boxes().map(\.step)
        #expect(steps.allSatisfy { $0.question != nil } && Step.back.question == nil)
        #expect(
            steps.compactMap(\.question)
                .allSatisfy { question in
                    page.sentences.contains { $0.asks(question) }
                }
        )
    }
}
