/// How the rims of the glass bend the weeks below them.
///
/// A round edge sends the eye inwards. So at the very edge one sees what lies deeper below the
/// glass, what lies there itself is not seen at all, and a little further in everything is where it
/// is. The outlines of things are bent and not a picture of them, so they stay sharp.
struct Bend {
    private let box: Box
    private let rim: Double
    /// The line of the columns, below which nothing rises.
    private let base: Double
    /// How far things move outwards at the very edge.
    private let across: Double
    /// How much of its height over the base a thing gains there.
    private let raised: Double

    /// The part of the glass between its rims.
    private var middle: ClosedRange<Double> {
        let left = box.left + rim
        return left...max(box.right - rim, left)
    }

    /// Creates the bend of the glass at the moment of a scale.
    init(_ shape: RunnerShape, on scale: StripScale) {
        box = shape.box
        rim = shape.rim
        base = scale.base
        // Among the days on site stand dates, and a date that is bent cannot be read.
        across = Design.Bend.across * rim * 1.0.mixed(with: Design.Bend.acrossOfDays, scale.share)
        // In a year on a phone weeks rest in the rims, and there a height is read. The glass of a
        // wide window covers no other week.
        let rests = scale.year * (1 - scale.space.wide)
        raised = Design.Bend.raised * rim * (1 - scale.share) * (1 - rests)
    }

    /// Returns a mark as it is seen in the glass, or nil when nothing of it is seen.
    ///
    /// A mark that touches no rim keeps its form.
    func seen(_ mark: Mark, on pixels: Pixels) -> Mark? {
        let between = between(pixels)
        if case .line(let line) = mark.form, line.end.top < base {
            return seen(line.sharp(on: between)).map { mark.formed(.line($0)) }
        }
        guard let outline = mark.form.inPieces, touches(outline) else {
            return mark.sharp(on: pixels)
        }
        let sharp = mark.sharp(on: between)
        return sharp.form.inPieces.flatMap { seen($0, of: sharp.form) }
            .map { sharp.formed(.outline($0)) }
    }

    /// Returns the pixels between which the edges lie that are seen in the glass.
    ///
    /// In a rim an edge does not go from pixel to pixel, because the rim makes leaps of that.
    func between(_ pixels: Pixels) -> Pixels { Pixels(density: pixels.density, sides: middle) }

    /// Returns where a point of the strip is seen, which can be beside the glass.
    ///
    /// The upright edge of a block that sinks below the line of the columns stays upright.
    func seen(_ spot: Spot) -> Spot {
        let isLeft = spot.left < box.middle
        let depth = isLeft ? spot.left - box.left : box.right - spot.left
        guard depth < rim else { return spot }
        let bend = bend(at: depth)
        let way = across * bend * bend
        let height = max(base - spot.top, 0)
        return Spot(
            left: isLeft ? spot.left - way : spot.left + way,
            top: spot.top + height - height / (1 - raised * bend * bend),
        )
    }

    /// Returns how far from the middle of the glass something may reach that is to be seen clear of
    /// both edges by some space.
    func reach(clear space: Double) -> Double {
        let bend = max(1 - space / rim, 0)
        return box.width.half - space - across * bend * bend
    }

    /// Returns how strongly that is bent which lies at a depth in a rim: from 1 for what is seen at
    /// the very edge to 0 for what is seen where it lies.
    ///
    /// What is seen at a place lies deeper by the way that the place is bent. So this solves a
    /// square equation for the place.
    private func bend(at depth: Double) -> Double {
        guard depth > across else { return 1 }
        let half = 1.0.half
        let part = across / rim
        return (half - (half * half - part * (1 - depth / rim)).squareRoot()) / part
    }

    /// Returns the outline of a form as it is seen, or nil when nothing of it is seen.
    ///
    /// The edge of a block is bent and not the line inside of it. So days at home and days on site
    /// end at the same places, also where a rim draws everything apart.
    private func seen(_ outline: Mark.Outline, of form: Mark.Form) -> Mark.Outline? {
        let space = box.grown(by: (outline.width ?? 0).half, atEnds: 0)
        let points = cut(outline).map { (spot: seen($0), inset: form.inset(at: $0)) }
        guard points.contains(where: { space.left < $0.spot.left && $0.spot.left < space.right })
        else { return nil }
        let line = points.map { spot, inset in
            Spot(left: spot.left + inset.across, top: spot.top + inset.down)
        }
        return Mark.Outline(points: line, width: outline.width)
    }

    private func touches(_ outline: Mark.Outline) -> Bool {
        !outline.points.allSatisfy { middle.contains($0.left) }
    }

    /// Returns a line at a target as it is seen, or nil when nothing of it is seen.
    ///
    /// Only the places of its ends go with a rim, as those of its days do. How high it stands is a
    /// value, so that is never bent.
    private func seen(_ line: Mark.Line) -> Mark.Line? {
        let places = [line.start, line.end].map { seen(Spot(left: $0.left, top: base)).left }
        guard places[1] > box.left, places[0] < box.right else { return nil }
        return Mark.Line(
            start: Spot(left: places[0], top: line.start.top),
            end: Spot(left: places[1], top: line.end.top),
            width: line.width,
        )
    }

    /// Returns the points of an outline, and one more wherever a piece goes over one of the places
    /// that divide the rims, so that a level edge can follow the bend.
    private func cut(_ outline: Mark.Outline) -> [Spot] {
        let count = (rim / Design.Bend.piece).rounded(.up)
        let depths = stride(from: 0, through: count, by: 1)
            .map { step in
                let bend = 1 - step / count
                return step / count * rim + across * bend * bend
            }
        let places = depths.map { box.left + $0 } + depths.reversed().map { box.right - $0 }
        return outline.cut(at: places)
    }
}
