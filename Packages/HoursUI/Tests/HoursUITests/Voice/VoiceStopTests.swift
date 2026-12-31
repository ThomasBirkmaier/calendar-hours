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
        let stops = test.stops()
        // The way back to today, the rules and the settings are buttons of their own.
        #expect(figures.today != nil)
        #expect(stops.map(\.element) == test.spoken(of: figures).figures)
        #expect(stops.map(\.order) == Array(stops.indices))
        #expect(Set(stops.map(\.id)).count == stops.count)
        #expect(stops.allSatisfy { !$0.box.isEmpty })
    }

    @Test(arguments: [false, true])
    func `the titles of a calendar or of the work are spoken behind it`(isWork: Bool) async throws {
        let test = try TestSession()
        await test.follow()
        test.finish(.tap(.hours(.month)))
        let others = try #require(try test.figures().others)
        let step = isWork ? others.work?.step : others.all.dropFirst().first?.step
        test.finish(try #require(step))
        if let title = try test.titles().first?.step { test.finish(title) }
        let titles = try test.titles()
            .flatMap { [$0.spoken] + ($0.isOpen ? $0.days.map(\.spoken) : []) }
        let stops = test.stops()
        let before = stops.filter { !$0.isBehindEvents }.map(\.element)
        let behind = stops.filter(\.isBehindEvents).map(\.element)
        #expect(titles.count > 1)
        let all = test.spoken(of: try test.figures()).figures
        #expect(before.map(\.spoken) + titles + behind.map(\.spoken) == all.map(\.spoken))
        #expect(behind.first?.tap == .step(.close))
        // The line itself opens the list again.
        #expect(before.last?.tap == .step(.tap(.others(.month))))
        let order = stops.map { VoiceOrder.priority(of: $0, in: stops) }
        #expect(zip(order, order.dropFirst()).allSatisfy { $0 > $1 })
        #expect(order.allSatisfy { VoiceOrder.strip < $0 && $0 < VoiceOrder.sentences })
        #expect(order[before.count - 1] > VoiceOrder.events)
        #expect(VoiceOrder.events > order[before.count])
        // The titles take no room from the weeks on the strip, which end with the screen.
        #expect(stops.last?.box.maxX == 440 && stops.map(\.box.maxX).max() == 440)
    }

    @Test(arguments: [nil, Step.tap(.hours(.month))])
    func `the notices speak for themselves`(step: Step?) async throws {
        let later = try SettingsDocument.later()
        let test = try TestSession { settings in
            let holiday = EventTitle("Public holiday")
            settings = settings.merged(with: later)
            settings.select(holiday, in: .holidays, isSelected: false, at: .now)
        }
        await test.follow()
        if let step { test.finish(step) }
        let notices = try test.figures().notices.map(\.words.spoken)
        #expect(notices.count == 2)
        let spoken = SpokenHome(.figures(try test.figures())).elements.map(\.spoken)
        #expect(Set(notices).isSubset(of: spoken))
        #expect(Set(notices).isDisjoint(with: test.stops().map(\.element.spoken)))
    }

    @Test(arguments: [
        Step.tap(.hours(.week)), .tap(.hours(.month)), .tap(.hours(.year)),
        .tap(.attendance(.week)), .tap(.attendance(.year)),
    ])
    func `the stop at a figure stays the same while something opens`(step: Step) async throws {
        let test = try TestSession()
        await test.follow()
        func names() -> [Tap: VoiceName] {
            let stops = test.stops()
            return Dictionary(
                stops.compactMap { stop in stop.element.tap.map { ($0, stop.id) } }
            ) { first, _ in first }
        }
        let rest = names()
        test.finish(step)
        let open = names()
        #expect(open[.step(step)] == rest[.step(step)])
        for (tap, name) in rest { #expect(open[tap] == nil || open[tap] == name) }
    }

    @Test(
        arguments: [
            nil, Step.tap(.hours(.week)), .tap(.hours(.month)), .tap(.hours(.year)),
            .tap(.others(.week)), .tap(.work(.week)), .tap(.work(.month)),
        ],
        [false, true],
    )
    func `a finger that explores the screen finds everything that can be tapped`(
        step: Step?,
        misses: Bool,
    ) async throws {
        let test = try TestSession { settings in
            guard misses else { return }
            let gone = CalendarDescription(title: "Days off", account: "Cloud")
            settings.assign(.vacation, to: gone, at: .now)
        }
        await test.follow()
        if let step { test.finish(step) }
        let boxes = test.stops()
            .filter { $0.element.tap != nil }
            .map(\.box)
        #expect(boxes.count > 4)
        #expect(boxes.allSatisfy { $0.width >= 24 && $0.height >= 24 })
        for (index, box) in boxes.enumerated() {
            for other in boxes.dropFirst(index + 1) {
                let shared = box.intersection(other)
                #expect(shared.isNull || min(shared.width, shared.height) < 0.001)
            }
        }
    }

    @Test(arguments: [nil, Step.tap(.hours(.week)), .tap(.attendance(.week))])
    func `everything is spoken where a finger opens it`(step: Step?) async throws {
        let test = try TestSession()
        await test.follow()
        if let step { test.finish(step) }
        let stops = test.stops()
        for figure in try test.boxes() {
            let stop = try #require(stops.first { $0.element.subject == figure.id })
            #expect(stop.box == figure.box && stop.element.tap == .step(figure.step))
        }
        #expect(
            stops.compactMap(\.identifier).prefix(2) == [
                "hours of the week", "days on site of the week",
            ]
        )
    }

    @Test(arguments: WideWindow.allCases)
    func `a wide window has a name for each figure as well`(window: WideWindow) async throws {
        let test = try TestSession()
        await test.follow()
        window.open(test)
        let names = test.stops().compactMap(\.identifier)
        #expect(names.count == 6 && Set(names).count == 6)
        #expect(names.first == "hours of the week")
    }
}
