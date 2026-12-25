import Testing

@testable import HoursScreen

/// The glass over a single week, from 188 to 252 with rims of 9.5 points, over columns at 570.
struct BentMarkTests {
    private static let round = Corners(upper: 3.5, lower: 0)

    private func seen(_ form: Mark.Form) -> Mark? {
        let scale = StripScale(.resting())
        let mark = Mark(form: form, tone: .siteAway, opacity: 0.5).turned(to: .site, 0.25)
        return Bend(RunnerShape(on: scale), on: scale).seen(mark, on: scale.pixels)
    }

    private func block(from left: Double, to right: Double, outline: Double? = nil) -> Mark.Form {
        let box = Box(left: left, top: 500.1, width: right - left, height: 40.1)
        return .block(Mark.Block(box: box, corners: Self.round, outline: outline))
    }

    private func line(from start: Spot, to end: Spot) -> Mark.Form {
        .line(Mark.Line(start: start, end: end, width: 1))
    }

    /// Returns the ends of a line at 460 as they are seen in the glass.
    private func target(from left: Double, to right: Double) -> [Spot] {
        seen(line(from: Spot(left: left, top: 460), to: Spot(left: right, top: 460)))?.line ?? []
    }

    private func outline(_ mark: Mark?) -> Mark.Outline? {
        if case .outline(let outline) = mark?.form { outline } else { nil }
    }

    /// Returns the longest way across from one point to the next.
    private func longest(_ points: [Spot]) -> Double {
        zip(points, points.dropFirst()).map { abs($0.left - $1.left) }.max() ?? 0
    }

    @Test
    func `a mark that touches no rim keeps its form on whole pixels`() {
        let mark = seen(block(from: 199.1, to: 241))
        #expect(mark?.block?.left == 199 && mark?.block?.right == 241)
        #expect(mark?.block.map { [$0.top, $0.bottom].map { $0.rounded() } } == [500, 540])
        #expect(mark?.corners == Self.round)
    }

    @Test
    func `a block that sinks below the line of the columns keeps its edges upright`() {
        for top in [500.0, 560, 570, 590] {
            let box = Box(left: 192, top: top, width: 30, height: 40)
            let block = Mark.Block(box: box, corners: Corners(upper: 0, lower: 0), outline: nil)
            let points = seen(.block(block))?.points ?? []
            let left = points.map(\.left).min() ?? 0
            let edge = points.filter { $0.left < left + 0.5 }
            #expect(left < 191 && Set(edge.map(\.left)).count == 1)
        }
    }

    @Test
    func `a small line below the line of the columns keeps its form at the edge as well`() {
        let start = Spot(left: 190.1, top: 570)
        let tick = seen(line(from: start, to: Spot(left: 190.1, top: 576)))
        #expect(tick?.line.map(\.top) == [570, 576] && tick?.line.first?.left != 190.1)
        let base = Spot(left: 0, top: 570.1)
        #expect(outline(seen(line(from: base, to: Spot(left: 440, top: 570.1)))) == nil)
    }

    @Test
    func `a text and a frame are never bent`() {
        let box = Box(left: 180, top: 500, width: 30, height: 19)
        let label = Mark.Form.label(Label(texts: ["12"], Design.Label.plain, room: box, .center))
        #expect(seen(label)?.form == label)
        let frame = seen(.frame(Mark.Frame(box: box, radius: 12, width: 1)))
        #expect(frame?.frame != nil && outline(frame) == nil)
    }

    @Test
    func `a line over the columns moves outwards in a rim and stays at its height`() {
        let edge = Box(left: 190.1, top: 460, width: 45, height: 40)
        let block = seen(
            .block(Mark.Block(box: edge, corners: .init(upper: 0, lower: 0), outline: nil))
        )
        let ends = target(from: 190.1, to: 235)
        // It goes as far as the edge of a block does, to the next pixel.
        let left = block?.points.map(\.left).min() ?? 0
        #expect(ends.count == 2 && left < 189.5)
        #expect(ends.allSatisfy { abs($0.top - 460) < 0.5 } && ends.last?.left == 235)
        #expect(abs((ends.first?.left ?? 0) - left) <= 1.0 / 6 + 1e-9)
        #expect((block?.points.map(\.top).min() ?? 460) < 458)
        // The rims bend nothing between them.
        #expect(target(from: 200, to: 235).map(\.left) == [200, 235])
    }

    @Test
    func `a line over the columns has one height all over the glass and vanishes beside it`() {
        let lines = stride(from: 150.0, to: 290, by: 0.7).map { target(from: $0, to: $0 + 20) }
        #expect(lines.count { !$0.isEmpty } > 100)
        #expect(Set(lines.joined().map(\.top)).count == 1)
        #expect(target(from: 160, to: 187).isEmpty && target(from: 253, to: 280).isEmpty)
    }

    @Test
    func `a block over a rim is bent there and sharp elsewhere`() {
        let mark = seen(block(from: 180, to: 230.1))
        let points = mark?.points ?? []
        #expect(outline(mark)?.isClosed == true && outline(mark)?.width == nil)
        #expect(mark?.tone == .siteAway && mark?.opacity == 0.5 && mark?.blend?.part == 0.25)
        // Between the rims its edges lie on whole pixels.
        #expect(points.map(\.left).max() == 230)
        let level = points.filter { $0.left > 197.5 && $0.left < 226 }.map(\.top)
        #expect(Set(level).isSubset(of: [500, 540 + 1.0 / 3]))
        // Even a small corner is round.
        let small = Mark.Outline(
            around: Box(left: 0, top: 0, width: 5, height: 9),
            Corners(upper: 1, lower: 0),
            width: nil,
        )
        #expect(small.points.count == 2 * 4 + 2)
        // In the rim its upper edge rises, and its pieces are short.
        let edge = points.filter { $0.left > 188 && $0.left < 197.4 && $0.top < 510 }
        #expect(edge.count >= 6 && longest(edge) <= 1.5)
        #expect(edge.allSatisfy { $0.top < 500 } && edge.map(\.left) == edge.map(\.left).sorted())
    }

    @Test
    func `an edge in a rim moves evenly and not from pixel to pixel`() {
        let places = stride(from: 194.0, to: 195, by: 0.05)
            .compactMap { seen(block(from: $0, to: 230))?.points.map(\.left).min() }
        let steps = zip(places, places.dropFirst()).map { $1 - $0 }
        #expect(steps.count == 19 && steps.allSatisfy { $0 > 0.05 && $0 < 0.15 })
    }

    @Test
    func `an outline keeps its width and stays inside`() {
        let block = seen(block(from: 210, to: 246, outline: 1))
        #expect(outline(block)?.isClosed == true && outline(block)?.width == 1)
        #expect(block?.points.map(\.left).min() == 210.5)
        let edge = (block?.points ?? []).filter { $0.left > 242.5 && $0.left < 251 && $0.top < 510 }
        #expect(edge.count >= 4 && longest(edge) <= 1.5)
    }

    @Test
    func `a day at home ends in the rims where a day on site does`() {
        for left in stride(from: 160.0, through: 246, by: 0.7) {
            let (filled, outlined) = (
                seen(block(from: left, to: left + 42)),
                seen(block(from: left, to: left + 42, outline: 1)),
            )
            #expect((filled == nil) == (outlined == nil))
            guard let area = filled?.points, let line = outlined?.points, !line.isEmpty
            else { continue }
            // Half of the line lies outside of its middle. A round corner at the very edge of the
            // glass is drawn apart so far that the line rises there by a pixel at most.
            for (edge, nearly) in [(\Spot.left, 1e-6), (\.top, 0.3)] {
                let (one, other) = (area.map { $0[keyPath: edge] }, line.map { $0[keyPath: edge] })
                #expect(abs((other.min() ?? 0) - 0.5 - (one.min() ?? 0)) < nearly)
                #expect(abs((other.max() ?? 0) + 0.5 - (one.max() ?? 0)) < nearly)
            }
        }
    }

    @Test
    func `a dot gets a round outline`() {
        let dot = Mark.Dot(middle: Spot(left: 240, top: 500), radius: 3.5, outline: nil)
        let points = seen(.dot(dot))?.points ?? []
        #expect(points.count >= 24)
        let inside = points.filter { $0.left < 242.5 }
        #expect(!inside.isEmpty)
        for point in inside {
            let (across, down) = (point.left - 240, point.top - 500)
            #expect(abs((across * across + down * down).squareRoot() - 3.5) < 1e-6)
        }
    }

    @Test
    func `what the rims do not show is left out`() {
        #expect(seen(block(from: 150, to: 192)) == nil && seen(block(from: 248, to: 290)) == nil)
        #expect(seen(block(from: 150, to: 193)) != nil && seen(block(from: 247, to: 290)) != nil)
    }
}
