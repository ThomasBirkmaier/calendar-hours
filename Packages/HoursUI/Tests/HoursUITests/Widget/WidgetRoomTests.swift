import CoreGraphics
import Testing

@testable import HoursUI

@Suite("The room in which a widget is arranged")
struct WidgetRoomTests {
    /// The arrangements of the medium widget, and how high a day of the week is in them.
    private static let arrangements = [
        (MediumPlaces.besideRates, WidgetDesign.Medium.day),
        (.alone, WidgetDesign.Medium.dayAlone),
        (.aboveNote, WidgetDesign.Medium.dayAlone),
    ]
    /// How far the notches of a target reach beyond the line that they stand at.
    private static let notches = 5.5
    /// How high the letters of the next row stand above their foot.
    private static let letters = 11.0

    @Test(arguments: [141.0, 148, 155, 158, 170, 182], arrangements)
    func `no row touches the marks of the one above it`(
        height: Double,
        arrangement: (places: MediumPlaces, day: Double),
    ) {
        let room = WidgetRoom(of: CGSize(width: 2 * height, height: height), in: .medium)
        let measures = WidgetMeasures(size: room.size, grid: PixelGrid(density: 3))
        let (places, day) = arrangement
        for index in places.rows.indices.dropLast() {
            let (row, next) = (places.rows[index], places.rows[index + 1])
            let line = row.line.map { $0 - row.foot + Self.notches } ?? 0
            let end = measures.height(of: row.foot) + line + (index == 0 ? day.half : 0)
            let head = measures.height(of: next.foot) - Self.letters
            #expect(head - end >= 4)
            // A hairline can lie half a pixel nearer.
            let level = measures.height(of: places.levels[index])
            #expect(level > end - 0.17 && level < head - 4)
        }
    }

    @Test(arguments: [(141.0, 141.0 / 155), (155, 1), (170, 1)])
    func `only a low widget gets smaller, and it fills its size`(height: Double, part: Double) {
        let size = CGSize(width: 292, height: height)
        let room = WidgetRoom(of: size, in: .medium)
        #expect(room.part == part)
        #expect(abs(room.size.width * part - size.width) < 0.001)
        #expect(abs(room.size.height * part - size.height) < 0.001)
    }

    @Test(arguments: [(321.0, 324.0), (364, 382), (378, 394), (382, 400)])
    func `a large widget is always arranged at the same height`(width: Double, height: Double) {
        let size = CGSize(width: width, height: height)
        let room = WidgetRoom(of: size, in: .large)
        #expect(WidgetRoom(of: size, in: .weeks) == room)
        #expect(abs(room.size.height - 394) < 0.001)
        #expect(abs(room.size.width * room.part - width) < 0.001)
        #expect(abs(room.size.height * room.part - height) < 0.001)
        // So nearly the same width is left in all of them.
        #expect((372...394).contains(room.size.width))
    }

    @Test
    func `a widget on the Lock Screen keeps its size`() {
        let size = CGSize(width: 76, height: 76)
        let room = WidgetRoom(of: size, in: .circle)
        #expect(room.size == size && room.part == 1)
    }
}
