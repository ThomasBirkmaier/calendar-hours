import Testing

@testable import HoursScreen
@testable import HoursUI

@Suite("The bars of an average week")
struct WeekShapeTests {
    @Test
    func `the bars stand in the height of which they are parts`() {
        #expect(ChoiceDesign.Week.height == Design.Choices.week)
    }
}
