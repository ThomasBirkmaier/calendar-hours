import CoreGraphics
import Testing

@testable import HoursUI

@Suite("Where a text stands")
struct TextPlaceTests {
    @Test(arguments: [
        (TextPlace.Lean.part(0), 10.0), (.part(0.5), 45), (.part(1), 80), (.around(60), 45),
        (.around(12), 10), (.around(300), 80),
    ])
    func `a text leaves the rest of its room where it is told to`(
        lean: TextPlace.Lean,
        left: Double,
    ) {
        let place = TextPlace(foot: 0, left: 10, right: 110, lean: lean)
        #expect(place.left(of: 30) == left)
    }

    @Test(arguments: [(TextPlace.Lean.part(0), 10.0), (.part(1), -20), (.around(40), 10)])
    func `a text that is wider than its room keeps to the edge it stands at`(
        lean: TextPlace.Lean,
        left: Double,
    ) {
        #expect(TextPlace(foot: 0, left: 10, right: 60, lean: lean).left(of: 80) == left)
        #expect(TextPlace(foot: 0, left: 60, right: 10, lean: lean).width == 0)
    }
}
