@testable import HoursScreen

/// What a drawing looks like once all marks lie on the screen in their order.
///
/// Two drawings that look alike are about the same here, whatever marks they are made of. So it
/// tells whether something jumps.
struct Seen {
    /// How much of its space the letters of a text cover.
    private static let ink = 0.45

    private var picture: Sheet
    /// Only the lines, all of them black and 3 points wide.
    ///
    /// Among everything else a hairline could come from nothing without being noticed.
    private var lines: Sheet
    /// How much is seen of each text, wherever it stands.
    private var texts: [String: Double] = [:]

    /// Creates what is seen in a part of the screen.
    private init(_ look: WeekDrawing.Look, in space: Box, square: Double) {
        // A line in it is a little wider here than on the screen.
        let sheet = Sheet(space.grown(by: 2, atEnds: 2), square: square)
        (picture, lines) = (sheet, sheet)
        for mark in look.drawing.marks { add(mark) }
        for text in look.texts { add(text) }
    }

    /// Returns how much two drawings are apart where they differ most, from 0 to 1.
    ///
    /// Larger squares are faster, but edges that lie on one another are less exact in them.
    static func distance(
        _ last: WeekDrawing.Look,
        _ next: WeekDrawing.Look,
        square: Double = 1,
    ) -> Double {
        guard let space = last.difference(from: next) else { return 0 }
        return Self(last, in: space, square: square)
            .distance(to: Self(next, in: space, square: square))
    }

    private func distance(to other: Self) -> Double {
        let words = Set(texts.keys).union(other.texts.keys)
            .map { abs(texts[$0, default: 0] - other.texts[$0, default: 0]) }
        return max(
            words.reduce(0, max),
            picture.distance(to: other.picture),
            lines.distance(to: other.lines),
        )
    }

    private mutating func add(_ mark: Mark) {
        let blend = mark.blend.map { mark.tone.grey.mixed(with: $0.tone.grey, $0.part) }
        let grey = blend ?? mark.tone.grey
        switch mark.form {
        case .block, .outline:
            guard let shape = mark.shape else { return }
            picture.lay(shape, less: mark.outline.map(shape.inside), grey, mark.opacity)
        case .dot(let dot):
            picture.lay(Shape(mark.bounds, radius: dot.radius), less: nil, grey, mark.opacity)
        case .line(let line):
            picture.lay(Shape(line.box(line.width)), less: nil, grey, mark.opacity)
            lines.lay(Shape(line.box(3)), less: nil, 0, mark.opacity)
        case .label(let label):
            let width = Ruler.width(of: label.texts.first ?? "", label.style)
            let spot = Spot(
                left: label.room.middle - width / 2,
                top: label.foot,
            )
            let place = TextAnchor(
                spot: spot,
                side: .leading,
                style: label.style,
                tone: mark.tone,
                opacity: mark.opacity,
            )
            add(WeekDrawing.Text(name: label.texts.first ?? "", place: place, width: width))
        case .frame, .fade: break
        }
    }

    private mutating func add(_ text: WeekDrawing.Text) {
        texts[text.name, default: 0] += text.place.opacity
        let part = text.place.opacity * Self.ink
        picture.lay(Shape(text.box), less: nil, text.place.tone.grey, part)
    }
}

extension Mark.Line {
    /// Returns the space of the line when it has some width.
    func box(_ width: Double) -> Box {
        let isUpright = start.left == end.left
        let box = Box(
            left: min(start.left, end.left),
            top: min(start.top, end.top),
            width: abs(end.left - start.left),
            height: abs(end.top - start.top),
        )
        return box.grown(by: isUpright ? width / 2 : 0, atEnds: isUpright ? 0 : width / 2)
    }
}

extension Tone {
    /// About how bright it is on a bright ground.
    var grey: Double {
        switch self {
        case .ink, .awayText: 0.07
        case .site: 0.17
        case .home: 0.27
        case .soft: 0.38
        case .rail, .now, .siteAway, .homeAway: 0.5
        case .edge: 0.64
        case .line: 0.82
        case .siteText, .pane, .open: 1
        }
    }
}
