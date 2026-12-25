public import Foundation
import HoursCore

extension StripPicture {
    private typealias Pointer = Design.Pointer

    /// Returns the picture in which a pointer reads something at a moment.
    ///
    /// The week or the day of the grid has its full tone there, and the label says more of it.
    public func read(by pointer: PointerReading, at moment: Date) -> Self {
        var picture = self
        picture.pointer = pointer.seen(at: moment)
        return picture
    }

    /// Writes the label of what the pointer reads.
    ///
    /// It lies on all other marks beside the glass. For a day of the week in the glass it stands
    /// beside this, on the left if it has room there.
    ///
    /// - Parameters:
    ///   - scale: Where weeks and days lie at this moment.
    ///   - width: Returns the width of a text on one line.
    /// - Returns: The marks of the label, or nothing where there is nothing to say.
    public func label(
        on scale: StripScale,
        width: @escaping (String, TextStyle) -> Double,
    ) -> [Mark] {
        guard let read = pointer.last, pointer.label > 0 else { return [] }
        let forms = texts(in: scale.pose).forms(of: read, with: scale.pose.shownCalendar)
        let way = Double(read.week) - scale.pose.week
        let rooms = rooms(on: scale)
        let label = PointerLabel(
            forms,
            over: scale.middle(of: read.week),
            in: way > Pointer.turn ? rooms.reversed() : rooms,
            Ruler(text: 1, width: width),
        )
        // While the strip runs away with its week, it changes the side where nobody sees it.
        let opacity = pointer.label * abs(way - Pointer.turn).part(of: 0...Pointer.turn)
        return (label?.marks ?? []).map { $0.faded(to: opacity).sharp(on: scale.pixels) }
    }

    /// Returns the free space above the weeks on the left and on the right of the glass.
    private func rooms(on scale: StripScale) -> [Box] {
        let glass = RunnerShape(on: scale).box
        let ends = [
            (scale.frame.left + Pointer.besideWindow, glass.left - Pointer.besideGlass),
            (glass.right + Pointer.besideGlass, scale.frame.right - Pointer.besideWindow),
        ]
        return ends.map { left, right in
            Box(
                left: left,
                top: scale.frame.top + Pointer.head,
                width: right - left,
                height: Pointer.height,
            )
        }
    }
}
