import HoursScreen
import Testing

@testable import HoursUI

@Suite("The arrangements of a widget")
struct WidgetShapeTests {
    @Test(arguments: [
        (WidgetShape.small, WidgetPage.Form.small, WidgetPage.Form.month),
        (.circle, .lockScreen, .roundMonth),
    ])
    func `the widget of the month asks for pages of its own`(
        shape: WidgetShape,
        week: WidgetPage.Form,
        month: WidgetPage.Form,
    ) {
        #expect(shape.form(of: .hours) == week && shape.form(of: .month) == month)
    }

    @Test
    func `the round widget of all periods has the week as well`() {
        #expect(WidgetShape.circle.form(of: .periods) == .roundWeek)
    }

    @Test
    func `the widget of seven weeks has an arrangement of its own for them`() {
        #expect(WidgetShape.large.form(of: .weeks) == .sevenWeeks)
        #expect(WidgetShape.weeks.form(of: .hours) == .sevenWeeks)
    }

    @Test
    func `the system colours all widgets of the Lock Screen and no other one`() {
        let shapes = [WidgetShape.small, .medium, .large, .weeks, .rectangle, .circle, .line]
        #expect(shapes.map(\.isOnWallpaper) == [false, false, false, false, true, true, true])
        let forms: [WidgetPage.Form] = [
            .small, .medium, .large, .sevenWeeks, .rectangle, .lockScreen, .lockScreen,
        ]
        #expect(shapes.map { $0.form(of: .hours) } == forms)
        #expect(shapes.filter(\.isLarge) == [.large, .weeks])
    }
}
