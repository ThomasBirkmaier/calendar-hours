import Testing

@testable import HoursUI

@Suite("How far the text of the settings scrolls")
struct SettingsGeometryTests {
    private static let row = 44.0

    private let geometry = SettingsGeometry(area: 360, text: 1)

    @Test(arguments: [(260.0, 37.0), (366.0, 40.0), (700.0, 52.0)])
    func `the sentences share the area within bounds`(area: Double, height: Double) {
        #expect(SettingsGeometry(area: area, text: 1).line == height)
    }

    @Test
    func `seven sentences fit without a question`() {
        let foot = geometry.top(of: 7, isIntroduced: true)
        #expect(foot < geometry.area)
    }

    @Test
    func `nothing scrolls when the question is in view`() {
        let top = geometry.top(of: 2, isIntroduced: false)
        #expect(geometry.offset(top: top, question: 100, row: Self.row, now: 0) == 0)
        #expect(geometry.offset(top: top, question: 100, row: Self.row, now: 30) == 30)
    }

    @Test
    func `the text scrolls no further than the question needs`() {
        let top = geometry.top(of: 6, isIntroduced: false)
        let offset = geometry.offset(top: top, question: 150, row: Self.row, now: 0)
        #expect(abs(top + geometry.line + 150 - (offset + geometry.area)) < 0.001)
        // The open word stays below the upper fade.
        #expect(offset <= top - 18)
    }

    @Test
    func `the open sentence comes back into view`() {
        let top = geometry.top(of: 1, isIntroduced: false)
        let offset = geometry.offset(top: top, question: 60, row: Self.row, now: 200)
        #expect(offset == top - 18)
    }

    @Test(arguments: 0..<7)
    func `the edge cuts a row in the middle when the choices go on`(place: Int) {
        let top = geometry.top(of: place, isIntroduced: false)
        let question = 18 + 12 * Self.row
        let offset = geometry.offset(top: top, question: question, row: Self.row, now: 0)
        #expect(offset >= 0 && offset <= max(top - 18, 0))
        guard offset > 0 else { return }
        let rows = (offset + geometry.area - top - geometry.line - 4) / Self.row
        #expect(abs(rows.truncatingRemainder(dividingBy: 1) - 0.5) < 0.001)
    }
}
