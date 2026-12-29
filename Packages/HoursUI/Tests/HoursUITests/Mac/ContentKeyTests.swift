import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The keys of a Mac without the Command key")
struct ContentKeyTests {
    private let test: TestSession

    private var place: Place { test.session.screen.place }

    init() throws {
        test = try TestSession()
    }

    /// Presses a key as somebody at the keyboard does.
    private func press(_ key: KeyEquivalent) throws {
        test.session.press(try #require(ContentKey(key)))
        test.rest()
    }

    @Test
    func `every key that is watched has a meaning, and Home and End have none`() {
        #expect(ContentKey.all.count == 6 && ContentKey.all.allSatisfy { ContentKey($0) != nil })
        #expect(ContentKey(.home) == nil && ContentKey(.end) == nil && ContentKey(.escape) == nil)
    }

    @Test
    func `up and down belong to a day, and beside the settings they lead nowhere`() {
        func left(at stop: ContentStop?, inSettings: Bool) -> Set<KeyEquivalent> {
            ContentKey.all.filter { key in
                ContentKey(key)?.counts(at: stop, inSettings: inSettings) == false
            }
        }
        #expect(left(at: .days, inSettings: false) == [.upArrow, .downArrow])
        for stop in [nil, .strip, .button(nil)] as [ContentStop?] {
            #expect(left(at: stop, inSettings: false).isEmpty)
            #expect(left(at: stop, inSettings: true) == [.upArrow, .downArrow])
        }
    }

    @Test
    func `the arrows go by one week and the page keys by four, also in a month`() throws {
        let start = test.week
        try press(.rightArrow)
        #expect(test.week == start + 1)
        test.finish(.tap(.hours(.month)))
        try press(.pageDown)
        #expect(test.week == start + 5)
        try press(.leftArrow)
        #expect(test.week == start + 4)
        try press(.pageUp)
        #expect(test.week == start && place.unit == .month)
    }

    @Test
    func `up and down lead to the next length of time and end at the last one`() throws {
        try press(.downArrow)
        #expect(place.unit == .week)
        try press(.upArrow)
        #expect(place.unit == .month)
        try press(.upArrow)
        #expect(place.unit == .year)
        try press(.upArrow)
        #expect(place.unit == .year)
        try press(.downArrow)
        #expect(place.unit == .month)
    }
}
