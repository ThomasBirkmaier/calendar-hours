import CoreGraphics
import Foundation
import HoursCore
import HoursDevice
import HoursScreen
import Testing

@testable import HoursUI

@MainActor
@Suite("What VoiceOver comes to above the strip")
struct VoiceStopTests {
    @Test(arguments: [nil, Step.tap(.hours(.week)), .tap(.hours(.year)), .tap(.attendance(.month))])
    func `the stops hold every element of the page in its order`(step: Step?) async throws {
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
        #expect(stops.map(\.order) == Array(stops.indices))
        #expect(Set(stops.map(\.id)).count == stops.count)
        #expect(stops.allSatisfy { !$0.box.isEmpty })
    }

    @Test(arguments: [
        Step.tap(.hours(.week)), .tap(.hours(.month)), .tap(.hours(.year)),
        .tap(.attendance(.week)), .tap(.attendance(.year)),
    ])
    func `the stop at a figure stays the same while something opens`(step: Step) async throws {
        let test = try TestSession()
        await test.follow()
        func names() throws -> [Tap: VoiceName] {
            let stops = test.measures.stops(of: try test.figures())
            return Dictionary(
                stops.compactMap { stop in stop.element.tap.map { ($0, stop.id) } }
            ) { first, _ in first }
        }
        let rest = try names()
        test.finish(step)
        let open = try names()
        #expect(open[.step(step)] == rest[.step(step)])
        for (tap, name) in rest { #expect(open[tap] == nil || open[tap] == name) }
    }

    @Test(arguments: [nil, Step.tap(.hours(.week)), .tap(.hours(.month)), .tap(.hours(.year))])
    func `a finger that explores the screen finds everything that can be tapped`(
        step: Step?
    ) async throws {
        let test = try TestSession { settings in
            guard step == nil else { return }
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await test.follow()
        if let step { test.finish(step) }
        let boxes = test.measures.stops(of: try test.figures())
            .filter { $0.element.tap != nil }
            .map(\.box)
        #expect(boxes.count > 6)
        for (index, box) in boxes.enumerated() {
            for other in boxes.dropFirst(index + 1) {
                let shared = box.intersection(other)
                #expect(shared.isNull || min(shared.width, shared.height) < 0.001)
            }
        }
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
            stops.compactMap(\.identifier).prefix(2) == [
                "hours of the week", "days on site of the week",
            ]
        )
    }
}
