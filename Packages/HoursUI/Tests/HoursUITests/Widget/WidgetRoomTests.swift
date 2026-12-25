import CoreGraphics
import Testing

@testable import HoursUI

@Suite("The room in which a widget is arranged")
struct WidgetRoomTests {
    private typealias Medium = WidgetDesign.Medium

    /// From the foot of a text to the lower end of the target on the line below it.
    private static let marks = Medium.week + Medium.day.half + 5.5
    /// How high the letters of the next row stand above their foot.
    private static let letters = 11.0

    @Test(arguments: [141.0, 148, 155, 158, 170, 182])
    func `no row touches the marks of the one above it`(height: Double) {
        let room = WidgetRoom(of: CGSize(width: 2 * height, height: height), hasRows: true)
        let measures = WidgetMeasures(size: room.size, grid: PixelGrid(density: 3))
        let feet = [Medium.first, Medium.second, Medium.third].map(measures.height)
        for (upper, lower) in zip(feet, feet.dropFirst()) {
            #expect(lower - Self.letters - (upper + Self.marks) >= 4)
        }
    }

    @Test(arguments: [(141.0, 141.0 / 155), (155, 1), (170, 1)])
    func `only a low widget gets smaller, and it fills its size`(height: Double, part: Double) {
        let size = CGSize(width: 292, height: height)
        let room = WidgetRoom(of: size, hasRows: true)
        #expect(room.part == part)
        #expect(abs(room.size.width * part - size.width) < 0.001)
        #expect(abs(room.size.height * part - size.height) < 0.001)
    }

    @Test
    func `a widget on the Lock Screen keeps its size`() {
        let size = CGSize(width: 76, height: 76)
        let room = WidgetRoom(of: size, hasRows: false)
        #expect(room.size == size && room.part == 1)
    }
}
