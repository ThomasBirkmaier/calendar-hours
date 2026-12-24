import Testing

@testable import HoursScreen

struct PixelsTests {
    /// Returns whether a place lies between two pixels.
    private func isSharp(_ place: Double, on pixels: Pixels) -> Bool {
        abs(place * pixels.density - (place * pixels.density).rounded()) < 1e-6
    }

    @Test(arguments: [1.0, 2, 3])
    func `both sides of a line lie between two pixels, near to where it was`(density: Double) {
        let pixels = Pixels(density: density)
        for width in [0.333, 0.667, 1, 1.333, 1.667, 4] {
            #expect(isSharp(pixels.width(width), on: pixels))
            #expect(pixels.width(width) >= 1 / density)
            #expect(abs(pixels.width(width) - width) <= 1 / density)
            for place in stride(from: 7.0, through: 9, by: 0.07) {
                let middle = pixels.middle(near: place, width: width)
                #expect(isSharp(middle - pixels.width(width) / 2, on: pixels))
                #expect(abs(middle - place) <= 0.5 / density + 1e-6)
                // A line on whole pixels stays there.
                #expect(abs(pixels.middle(near: middle, width: width) - middle) < 1e-6)
            }
        }
    }

    @Test
    func `the last digits of a place in the middle of a pixel do not decide where it goes`() {
        let pixels = Pixels(density: 2)
        for middle in [-3.25, 7.25, 1_023.75] {
            for place in [middle.nextDown, middle, middle.nextUp] {
                #expect(pixels.edge(near: place) == middle + 0.25)
            }
        }
    }

    @Test
    func `the widths of the design are whole pixels on the sharpest screens`() {
        let widths = [0.333, 0.667, 1, 1.333, 1.667].map { Pixels.sharpest.width($0) * 3 }
        #expect(widths.map { $0.rounded() } == [1, 2, 3, 4, 5])
        #expect(widths.allSatisfy { abs($0 - $0.rounded()) < 1e-6 })
    }

    @Test
    func `boxes that touch still touch, and none vanishes`() {
        let pixels = Pixels(density: 2)
        for place in stride(from: 7.0, through: 8, by: 0.07) {
            let upper = pixels.box(Box(left: 3.3, top: 2, width: 9.1, height: place - 2))
            let lower = pixels.box(Box(left: 3.3, top: place, width: 9.1, height: 0.1))
            #expect(upper.bottom == lower.top && upper.right == lower.right)
            #expect(lower.height == 0.5 && [upper.left, upper.width] == [3.5, 9])
        }
    }
}
