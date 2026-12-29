import CoreGraphics
import HoursScreen
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The gear in the bar of the window")
struct SettingsGearTests {
    private static let side = 40

    /// The gear at rest and with the settings open.
    private let gears: [Drawing]

    init() async throws {
        let test = try TestSession()
        await test.follow()
        let words = try test.figures().settings
        gears = [false, true]
            .map { isOpen in
                let gear = SettingsGear(text: words, isOpen: isOpen) { tap in
                    Issue.record("Nobody has asked for \(tap).")
                }
                let length = Double(Self.side)
                return Drawing(
                    of: gear.buttonStyle(.plain).frame(width: length, height: length),
                    on: .white,
                    width: Self.side,
                    height: Self.side,
                )
            }
    }

    @Test
    func `its sign looks the same before and after its turn`() {
        #expect(gears.allSatisfy { $0.isPainted(from: 0, to: Self.side) })
        let differences = (0..<Self.side)
            .flatMap { row in
                (0..<Self.side)
                    .filter { gears[0].isPainted($0, row) != gears[1].isPainted($0, row) }
            }
        // The edges of its teeth fall on other parts of a pixel.
        #expect(differences.count < 80)
    }

    @Test
    func `it stands on a round ground while the settings are open`() {
        // Beside the sign, and beyond the ground in a corner.
        #expect(gears.map { $0.brightness(7, 20) < 240 } == [false, true])
        #expect(gears.map { $0.brightness(7, 20) > 200 } == [true, true])
        #expect(gears.allSatisfy { $0.brightness(7, 7) == 255 })
    }
}
