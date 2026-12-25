import Testing

@testable import HoursScreen

/// The measure that tells whether something jumps.
struct SeenTests {
    private let box = Box(left: 100, top: 100, width: 60, height: 24)

    /// Returns how much two pictures of some marks are apart.
    private func distance(_ last: [Mark], _ next: [Mark]) -> Double {
        Seen.distance(
            WeekDrawing.Look(WeekDrawing(marks: last, rows: [], note: nil)),
            WeekDrawing.Look(WeekDrawing(marks: next, rows: [], note: nil)),
        )
    }

    private func block(_ radius: Double, outline: Double? = nil, _ tone: Tone = .site) -> Mark {
        let corners = Corners(upper: radius, lower: radius)
        return Mark(
            form: .block(Mark.Block(box: box, corners: corners, outline: outline)),
            tone: tone,
            opacity: 1,
        )
    }

    private func outline(left: Double, right: Double) -> Mark {
        Mark(
            form: .outline(Mark.Outline(filling: box, left: left, right: right)),
            tone: .site,
            opacity: 1,
        )
    }

    @Test
    func `a block looks like the outline of the same space`() {
        #expect(distance([block(5)], [outline(left: 5, right: 5)]) < 0.05)
        #expect(distance([block(0)], [outline(left: 0, right: 0)]) < 0.001)
    }

    @Test
    func `it notices round corners, an outline and its width`() {
        #expect(distance([block(5)], [block(0)]) > 0.15)
        #expect(distance([block(5)], [outline(left: 5, right: 0)]) > 0.15)
        #expect(distance([block(5)], [block(5, outline: 1)]) > 0.5)
        #expect(distance([block(5, outline: 1)], [block(5, outline: 3)]) > 0.2)
        #expect(distance([block(5, outline: 1)], []) > 0.15)
    }

    @Test
    func `it notices what lies in front`() {
        let ground = block(0, .open)
        #expect(distance([ground, block(0)], [block(0), ground]) > 0.8)
        #expect(distance([ground], []) == 0)
    }

    @Test
    func `it notices a hairline and a text`() {
        let line = Mark.Line(
            start: Spot(left: 10, top: 50),
            end: Spot(left: 90, top: 50),
            width: 0.33,
        )
        let hair = Mark(form: .line(line), tone: .line, opacity: 0.4)
        #expect(distance([hair], []) > 0.15)
        let label = Label(texts: ["Focus"], Design.Text.title, room: box, .center)
        let text = Mark(form: .label(label), tone: .ink, opacity: 1)
        #expect(distance([text], [text.faded(to: 0.5)]) > 0.4)
    }
}
