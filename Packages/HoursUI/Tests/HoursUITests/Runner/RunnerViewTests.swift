import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The runner with glass and without")
struct RunnerViewTests {
    @Test(arguments: [
        (false, ColorSchemeContrast.standard, true), (true, .standard, false),
        (false, .increased, false), (true, .increased, false),
    ])
    func `each of the two settings takes the glass away`(
        reducesTransparency: Bool,
        contrast: ColorSchemeContrast,
        isGlass: Bool,
    ) {
        let seen = RunnerView.isGlass(
            reducesTransparency: reducesTransparency,
            contrast: contrast,
        )
        #expect(seen == isGlass)
    }
}
