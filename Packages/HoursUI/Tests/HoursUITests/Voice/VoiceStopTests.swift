import CoreGraphics
import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What VoiceOver comes to above the strip")
struct VoiceStopTests {
    @Test(arguments: [nil, Step.tap(.hours(.week)), .tap(.hours(.year)), .tap(.attendance(.month))])
    func `everything is spoken once and in the order of the page`(step: Step?) async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.move(-1))
        if let step { test.finish(step) }
        let figures = try test.figures()
        let all = SpokenHome(.figures(figures)).elements
        let stops = test.measures.stops(of: figures)
        // The way back to today, the rules and the settings are buttons of their own.
        #expect(figures.today != nil)
        #expect(stops.map(\.element) == all.dropLast(3))
        #expect(stops.map(\.id) == Array(stops.indices))
        let strip = test.measures.heights.strip
        #expect(stops.allSatisfy { !$0.box.isEmpty && $0.box.maxY <= strip })
    }

    @Test
    func `a figure is spoken where a finger opens it`() async throws {
        let test = try TestSession()
        await test.follow()
        let figures = try test.figures()
        let stops = test.measures.stops(of: figures)
        for figure in test.measures.boxes(of: figures) {
            let stop = try #require(stops.first { $0.element.tap == .step(figure.id) })
            #expect(stop.box == figure.box)
        }
        #expect(
            stops.compactMap(\.name).prefix(2) == ["hours of the week", "days on site of the week"]
        )
    }
}
