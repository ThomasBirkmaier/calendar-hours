import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The foot of the list of events")
struct EventsFadeTests {
    /// Returns how bright a black list on a white ground is at some heights, when 40 points of it
    /// are seen.
    private static func brightness(
        at rows: [Int],
        fade: Double?,
        below: Double = 0,
        rest: Double = 0,
    ) -> [UInt8] {
        let watch = ScrollWatch()
        watch.reach.rest = below
        let view = Color.black.mask {
            EventsFade(height: 40, fade: fade, rest: rest, watch: watch)
        }
        let drawing = Drawing(of: view, on: .white)
        return rows.map { drawing.brightness(50, $0) }
    }

    @Test
    func `the last line dissolves where the list goes on`() {
        let fading = Self.brightness(at: [25, 28, 33, 38, 41], fade: 14)
        #expect(fading.first == 0 && fading.last == 255)
        #expect(zip(fading, fading.dropFirst()).allSatisfy { $0 < $1 })
        #expect(Self.brightness(at: [25, 39, 41], fade: 0) == [0, 0, 255])
    }

    @Test
    func `below a finger only what is left of the list dissolves`() {
        let foot = [25, 28, 33, 38, 41]
        let far = Self.brightness(at: foot, fade: nil, below: 200)
        #expect(far == Self.brightness(at: foot, fade: 14))
        #expect(Self.brightness(at: foot, fade: nil) == [0, 0, 0, 0, 255])
        // What is free below the last day is no part of the list.
        let last = Self.brightness(at: foot, fade: nil, below: 30, rest: 30)
        #expect(last == [0, 0, 0, 0, 255])
        let near = Self.brightness(at: foot, fade: nil, below: 35, rest: 30)
        #expect(near[2] == 0 && near[3] > 0)
    }
}
