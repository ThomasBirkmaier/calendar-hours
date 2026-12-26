import HoursCore
import HoursScreen
import Testing

@testable import HoursUI

@Suite("The sizes of the window")
struct WindowSizeTests {
    @Test(arguments: [1.0, 2.0])
    func `the weeks have room in the smallest content, but not in one that is much lower`(
        density: Double
    ) {
        func room(_ height: Double) -> Room {
            Room(
                size: Size(width: WindowSize.leastWidth, height: height),
                density: density,
                hasTitleBar: true,
            )
        }
        #expect(room(WindowSize.leastHeight).fits)
        #expect(!room(WindowSize.leastHeight - 30).fits)
    }
}
