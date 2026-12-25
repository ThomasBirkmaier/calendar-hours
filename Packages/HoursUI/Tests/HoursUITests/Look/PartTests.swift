import CoreGraphics
import Testing

@testable import HoursUI

@Suite("Parts of a way")
struct PartTests {
    @Test(arguments: [(0.0, 0.0), (0.2, 0), (0.4, 0.5), (0.6, 1), (3, 1)])
    func `what comes on a part of the way is there at its end`(place: Double, part: Double) {
        #expect(abs(place.part(of: 0.2...0.6) - part) < 0.000001)
        #expect(abs(place.rest(of: 0.2...0.6) - (1 - part)) < 0.000001)
    }

    @Test
    func `a number goes over into another one`() {
        #expect(10.0.mixed(with: 20, 0) == 10)
        #expect(10.0.mixed(with: 20, 0.25) == 12.5)
        #expect(10.0.mixed(with: 20, 1) == 20)
    }
}
