/// Draws the line over the weeks at the height of their target hours, with a fine step from one
/// week to the next.
struct TargetPicture {
    let columns: ChangingWeeks<WeekColumn>
    let scale: StripScale

    /// How much of the line is seen, from 0 to 1, because days have no height that means hours.
    var opacity: Double { 1 - scale.share.part(of: Design.Target.goes) }

    /// Returns the marks of a week, or none when it has no target.
    func marks(of number: Int) -> [Mark] {
        guard opacity > 0, let column = columns[number], let target = column.target,
            let level = level(of: number)
        else { return [] }
        let start = Spot(left: scale.middle(of: number) - scale.width.half, top: level)
        let end = Spot(left: start.left + scale.width, top: level)
        // Over the bars of a year, 53 steps would look like a fence, and free weeks have no line at
        // all.
        let steps = 1 - scale.melting
        let line = steps.mixed(with: 1, target.part(of: Design.Target.comesInYear))
        // Where all blocks are full, the line is seen without air, which would cut a day into two,
        // and only in its darkest tone.
        let onSite = scale.pose.onSite
        let marks =
            [
                mark(from: start, to: end, width: Design.Target.air, .open)
                    .faded(to: steps * onSite),
                mark(from: start, to: end, width: scale.space.canvas.targetLine, .ink)
                    .turned(to: .soft, scale.melting * onSite)
                    .faded(to: line),
            ] + [step(to: start, from: number - 1)].compactMap { $0?.faded(to: steps) }
        return marks.map { $0.faded(to: column.targetPart) }
    }

    /// Returns how much a week has a target, from 0 to 1.
    func part(of number: Int) -> Double { columns[number]?.seenTarget ?? 0 }

    /// Returns the height of the line over a week, or nil when it has no target.
    ///
    /// A target of no hours still stands clear of the line on which the columns stand.
    func level(of number: Int) -> Double? {
        columns[number]?.target
            .map { hours in
                scale.base - max(scale.height(of: hours), Design.Target.lowest)
            }
    }

    /// Returns the line that leads up or down to where the line over a week begins, or nil when the
    /// week before has the same height or no target.
    ///
    /// A year of a wide window keeps these lines, but none that comes from the year before.
    private func step(to start: Spot, from last: Int) -> Mark? {
        guard let level = level(of: last), level != start.top else { return nil }
        let corner = Spot(left: start.left, top: level)
        return mark(from: corner, to: start, width: Design.Line.hair, .ink)
            .faded(to: part(of: last))
            .faded(to: 1.0.mixed(with: scale.visibility(of: last), scale.space.wide))
    }

    private func mark(from start: Spot, to end: Spot, width: Double, _ tone: Tone) -> Mark {
        let line = Mark.Line(start: start, end: end, width: width)
        return Mark(form: .line(line), tone: tone, opacity: opacity)
    }
}
