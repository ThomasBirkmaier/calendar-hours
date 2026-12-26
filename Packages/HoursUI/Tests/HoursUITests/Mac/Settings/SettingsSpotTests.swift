import CoreGraphics
import Testing

@testable import HoursUI

@Suite("Where the window of the settings opens for the first time")
struct SettingsSpotTests {
    private let display = CGRect(x: 0, y: 40, width: 1_800, height: 1_070)
    private let size = CGSize(width: 440, height: 360)

    /// Returns where it opens beside a window whose times end 260 below its upper edge.
    private func corner(beside figures: CGRect, height: Double = 360) -> CGPoint {
        SettingsSpot(figures: figures, times: figures.minY + 260, display: display)
            .corner(for: CGSize(width: 440, height: height))
    }

    @Test
    func `it stands beside the other window, on the right and else on the left`() {
        let middle = CGRect(x: 200, y: 150, width: 1_120, height: 720)
        #expect(corner(beside: middle) == CGPoint(x: 1_336, y: 150))
        let onRight = middle.offsetBy(dx: 480, dy: 0)
        #expect(corner(beside: onRight) == CGPoint(x: 680 - 16 - 440, y: 150))
        // One point more, and it has no room on the right any more.
        #expect(corner(beside: middle.offsetBy(dx: 24, dy: 0)).x == 1_360)
        #expect(corner(beside: middle.offsetBy(dx: 25, dy: 0)).x != 1_361)
    }

    @Test
    func `without room beside it, it leaves the week and its times uncovered`() {
        let full = CGRect(x: 0, y: 0, width: 1_800, height: 1_169)
        #expect(corner(beside: full) == CGPoint(x: 10, y: 268))
    }

    @Test
    func `its lower edge stays above that of the display`() {
        let low = CGRect(x: 200, y: 900, width: 1_120, height: 200)
        #expect(corner(beside: low).y == display.maxY - 10 - 360)
        #expect(corner(beside: low, height: 2_000).y == display.minY)
    }
}
