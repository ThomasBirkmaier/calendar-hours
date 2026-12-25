import HoursCore
import SwiftUI
import Testing

@testable import HoursUI

@MainActor
@Suite("The whole screen")
struct RootViewTests {
    @Test(arguments: [(ColorScheme.light, 0xF8), (.dark, 0x07)])
    func `the ground goes to every corner`(scheme: ColorScheme, grey: Int) throws {
        // Without access there is only a text at the top.
        let session = try TestSession(access: .denied).session
        let view = RootView(session: session).environment(\.colorScheme, scheme)
        let drawing = Drawing(of: view, on: .red)
        #expect(abs(Int(drawing.brightness(99, 99)) - grey) <= 1)
        #expect(abs(Int(drawing.brightness(0, 99)) - grey) <= 1)
    }
}
