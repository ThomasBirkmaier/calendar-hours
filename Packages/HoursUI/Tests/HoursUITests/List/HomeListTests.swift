import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The list for large text")
struct HomeListTests {
    private let test: TestSession

    init() throws {
        test = try TestSession()
    }

    /// Fails, because nobody taps while a list is measured.
    private static func isNotTapped(_ tap: Tap) {
        Issue.record("Nobody has asked for \(tap).")
    }

    /// Returns how high the list is now, without its buttons of glass.
    private func height() throws -> Double {
        let place = test.session.screen.place
        let list = HomeList(figures: try test.figures(), unit: place.unit, take: Self.isNotTapped)
        let renderer = ImageRenderer(content: list.content.frame(width: 390))
        return try #require(renderer.cgImage.map { Double($0.height) })
    }

    @Test
    func `the text decides whether there is a list`() {
        #expect(test.session.screen.room.fits)
        let room = Room(size: Size(width: 440, height: 860), text: 3)
        test.session.adapt(to: room, reducesMotion: false)
        #expect(!test.session.screen.room.fits)
    }

    @Test(arguments: [Period.Unit.week, .month, .year])
    func `what opens comes out below its figure`(unit: Period.Unit) async throws {
        await test.follow()
        let rest = try height()
        for open in [Place.Open.hours(unit), .attendance(unit)] {
            test.finish(.tap(open))
            // At least three rows for a finger come out.
            #expect(try height() >= rest + 3 * 44)
            test.finish(.back)
        }
        #expect(try height() == rest)
    }

    @Test
    func `a calendar shows its events below it`() async throws {
        await test.follow()
        let rest = try height()
        let calendar = try #require(test.figures().others?.all.first)
        test.finish(calendar.step)
        #expect(try height() > rest)
    }
}
