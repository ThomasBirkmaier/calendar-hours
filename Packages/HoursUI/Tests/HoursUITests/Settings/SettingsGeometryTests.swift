import HoursScreen
import Testing

@testable import HoursUI

@Suite("How far the text of the settings scrolls")
struct SettingsGeometryTests {
    private static let rows = QuestionRows(count: 12, height: 44, texts: 0)

    private let geometry = SettingsGeometry(
        area: 360,
        fitsText: false,
        text: 1,
        line: 40,
        sizes: .touch,
    )

    // The last one, about the other calendars, comes once the introduction has gone.
    @Test
    func `all sentences fit without a question`() {
        #expect(geometry.top(of: 7, isIntroduced: true) < geometry.area)
        #expect(geometry.top(of: 8, isIntroduced: false) < geometry.area)
    }

    @Test(arguments: [
        (Size(width: 375, height: 667), 1.0), (Size(width: 402, height: 874), 1.2),
        (Size(width: 440, height: 860), 1.2),
    ])
    func `an introduction, all sentences and the last line fit into the room of a screen`(
        size: Size,
        text: Double,
    ) {
        let room = Room(size: size, text: text)
        let area = room.sentences.height
        let fitted = SettingsGeometry(
            area: area,
            fitsText: false,
            text: text,
            line: room.sentenceLine,
            sizes: .touch,
        )
        #expect(fitted.height(of: 7, isIntroduced: true) <= area)
        #expect(fitted.height(of: 8, isIntroduced: false) <= area)
    }

    @Test
    func `nothing scrolls when the question is in view`() {
        let top = geometry.top(of: 2, isIntroduced: false)
        #expect(geometry.offset(top: top, question: 100, rows: Self.rows, now: 0) == 0)
        #expect(geometry.offset(top: top, question: 100, rows: Self.rows, now: 30) == 30)
    }

    @Test
    func `the text scrolls no further than the question needs`() {
        let top = geometry.top(of: 6, isIntroduced: false)
        let offset = geometry.offset(top: top, question: 150, rows: Self.rows, now: 0)
        #expect(abs(top + geometry.line + 150 - (offset + geometry.area)) < 0.001)
        // The open word stays below the upper fade.
        #expect(offset <= top - 18)
    }

    @Test
    func `the open sentence comes back into view`() {
        let top = geometry.top(of: 1, isIntroduced: false)
        let offset = geometry.offset(top: top, question: 60, rows: Self.rows, now: 200)
        #expect(offset == top - 18)
    }

    @Test(arguments: 0..<8, [(44.0, 0.0), (44, 57), (48, 0)])
    func `the edge cuts a row in the middle when the choices go on`(
        place: Int,
        row: (height: Double, text: Double),
    ) {
        let choices = QuestionRows(count: 12, height: row.height, texts: row.text > 0 ? 1 : 0)
        let top = geometry.top(of: place, isIntroduced: false)
        let question = 4 + row.text + 12 * row.height + 14
        let offset = geometry.offset(top: top, question: question, rows: choices, now: 0)
        #expect(offset >= 0 && offset <= max(top - 18, 0))
        let seen = offset + geometry.area - top - geometry.line - 4 - row.text
        let miss = abs((seen / row.height).truncatingRemainder(dividingBy: 1) - 0.5)
        // The first sentences stand so high that the text can scroll only a little for them.
        let most = [0.5, 0.3]
        #expect(miss <= (place < most.count ? most[place] : 0.001))
    }

    @Test
    func `a question so long that it fills the area begins below its word`() {
        let top = geometry.top(of: 3, isIntroduced: true)
        let offset = geometry.offset(top: top, question: 900, rows: Self.rows, now: 0)
        #expect(top - offset >= 18 && top - offset < 18 + 44)
    }
}
