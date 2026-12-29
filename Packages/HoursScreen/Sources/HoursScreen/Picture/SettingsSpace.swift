/// Where the text of the settings stands at one moment.
public struct SettingsSpace: Hashable, Sendable {
    /// Its columns from left to right, of which only a page has two.
    ///
    /// In each of them the text scrolls when it is longer.
    public let columns: [Box]
    /// The height of a line of the sentences, so that all of them fit.
    public let line: Double
    /// The upper edge of what still covers the text.
    public let edge: Double
    /// How much is seen of the text above this edge, from 0 to 1.
    public let seen: Double
}

extension Room {
    private typealias Curtain = Design.Curtain
    private typealias Page = Design.PageWay
    private typealias Sheet = Design.SheetWay

    private var columnOfSheet: Box {
        column(on: restOfSheet.month, from: Curtain.head, to: settingsOfSheet.month.top)
    }

    private var columnsOfPage: [Box] {
        let (page, end) = (restOfPage, settingsOfPage.month.top)
        return [page.month, page.year]
            .map { column(on: $0, from: page.heights.line + Curtain.headOfPage, to: end) }
    }

    /// Returns where the text of the settings stands at one moment.
    ///
    /// On the way to another arrangement it goes where it stands and comes where it will.
    public func settingsSpace(_ pose: Pose) -> SettingsSpace {
        let (way, heights) = (arrangementWay(pose), heights(pose))
        let settings = pose.settings.clamped(to: 0...1)
        let comes = settings.part(of: Curtain.comes)
        if way.hasPlacesOfSheet {
            let box = columnOfSheet
            return SettingsSpace(
                columns: [box],
                line: line(in: box, for: Curtain.sentencesOfSheet),
                edge: heights.month.top,
                seen: comes * way.sheet.part(of: Sheet.monthComes),
            )
        }
        guard way.hasPlacesOfPage else {
            return SettingsSpace(
                columns: [sentences],
                line: sentenceLine,
                edge: heights.headline - Design.Settings.edge * text,
                seen: settings.part(of: Design.Settings.comes)
                    * (1 - way.page.part(of: Page.othersGo)),
            )
        }
        let boxes = columnsOfPage
        return SettingsSpace(
            columns: boxes,
            line: line(in: boxes[0], for: Curtain.sentencesOfPage),
            edge: boxes[0].top.mixed(with: heights.month.top, settings),
            seen: comes * way.page.part(of: Page.othersCome) * (1 - way.sheet.part(of: Sheet.goes)),
        )
    }

    /// Returns the hairline at the edge of the text that the days of a page uncover as they are
    /// pressed together, or nil while there is none.
    ///
    /// In the end it lies on the ones above month and year, which take its place.
    public func curtain(_ pose: Pose) -> Mark? {
        let part = settingsWay(pose).days
        let seen = part.part(of: Curtain.edgeComes) * (1 - part.part(of: Curtain.edgeGoes))
        guard seen > 0 else { return nil }
        let (columns, top) = (columns(pose), settingsSpace(pose).edge)
        let line = Mark.Line(
            start: Spot(left: columns.left, top: top),
            end: Spot(left: columns.right, top: top),
            width: Design.Line.hair,
        )
        return Mark(form: .line(line), tone: .line, opacity: seen).sharp(on: pixels)
    }

    /// Returns the height of a line so that so many sentences fit into a column with the line of
    /// the links.
    private func line(in box: Box, for sentences: Int) -> Double {
        let space = box.height + Design.Settings.textHead - canvas.links
        let line = space / Double(sentences)
        // Half points are sharp on every screen, and rounded up the last line would be cut.
        let whole = line.clamped(to: canvas.sentences)
        return (whole + whole).rounded(.down).half
    }

    private func column(on leaf: Leaf, from top: Double, to foot: Double) -> Box {
        Box(left: leaf.left, top: top, width: leaf.right - leaf.left, height: foot - top)
    }
}
