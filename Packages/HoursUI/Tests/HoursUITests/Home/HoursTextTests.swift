import CoreGraphics
import HoursCore
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("How the hours of a period stand there")
struct HoursTextTests {
    /// Draws the hours alone and returns the darkest of their pixels.
    private func darkest(of hours: HoursFigure) -> UInt8 {
        let text = HoursText(hours: hours, size: 20).frame(width: 200, height: 40)
        return Drawing(of: text, on: .white, width: 200, height: 40)
            .contents(of: CGRect(x: 0, y: 0, width: 200, height: 40))
            .min() ?? 0
    }

    @Test
    func `the hours of a month without work step back, as those of a week do`() async throws {
        let test = try await TestSession.office(["Review"], daysLater: 0)
        test.finish(.tap(.hours(.month)))
        let worked = try test.figures().month.hours
        #expect(worked.tone == .ink && darkest(of: worked) < 40)
        test.finish(.move(-3))
        let zero = try test.figures().month.hours
        #expect(zero.actual.content == "0")
        #expect(zero.tone == .soft && darkest(of: zero) > 80)
        #expect(try test.figures().week.hours.tone == .soft)
    }

    @Test
    func `the digits of a target roll down when only the target falls`() async throws {
        func number(_ weekly: Double, after steps: Step...) async throws -> Double {
            let test = try TestSession { settings in
                let january = Month(1, of: 2_026)
                let hours = Duration.seconds(weekly * 3_600)
                try? settings.setTarget(hours, from: january, at: .distantFuture)
            }
            await test.follow()
            test.finish(.tap(.hours(.month)))
            for step in steps { test.finish(step) }
            let hours = try test.figures().month.hours
            #expect(hours.targetNumber != nil)
            return try #require(HoursText(hours: hours, size: 20).number)
        }
        let usual = try await number(36)
        #expect(try await number(30) < usual)
        // October has fewer hours than September, which count more than any target.
        #expect(try await number(1, after: .move(-1)) > usual)
    }

    @Test
    func `digits roll by the value of a figure, and a word fades`() {
        #expect(Rolling.transition(from: "7.5", to: "8", 8) == .numericText(value: 8))
        #expect(Rolling.transition(from: "Off", to: "8", 8) == .opacity)
        #expect(Rolling.transition(from: "8", to: "Off", 0) == .opacity)
        #expect(Rolling.transition(from: "8", to: "+2", nil) == .opacity)
    }
}
