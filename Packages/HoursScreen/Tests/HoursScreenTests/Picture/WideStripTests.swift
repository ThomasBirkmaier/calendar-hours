import HoursCore
import Testing

@testable import HoursScreen

/// The edges, the letters and the grid of the strip in a window.
struct WideStripTests {
    private static let page = Size(width: 860, height: 600)
    private static let sheet = Size(width: 1_120, height: 720)

    /// Returns the letters of the weekdays in a window.
    private func letters(_ open: Place.Open, in window: Size) -> [Label] {
        WeekdayLabels(scale: Room.window(window).scale(open)).marks.compactMap(\.label)
    }

    @Test(arguments: [Size(width: 440, height: 700), page, sheet])
    func `the grid begins 20 below the top in every window, 10 lower than on a phone`(
        window: Size
    ) {
        let scale = Room.window(window).scale(.attendance(.week))
        let rows = Weekday.allCases.prefix(5).map(scale.level)
        #expect(abs(rows[0] - scale.row / 2 - scale.frame.top - 20) < 1e-9)
        #expect(abs(rows[4] + scale.row / 2 - scale.frame.bottom) < 1e-9)
        let phone = Room(size: Size(width: 440, height: 860)).scale(.attendance(.week))
        #expect(abs(phone.level(of: .monday) - phone.row / 2 - phone.frame.top - 10) < 1e-9)
    }

    @Test(arguments: [page, sheet])
    func `the letters of the weekdays stand 14 from the edge, and 20 before a year`(window: Size) {
        for open in [Place.Open.attendance(.week), .attendance(.month)] {
            #expect(letters(open, in: window).map(\.room.middle) == [14, 14, 14, 14, 14])
        }
        let year = Room.window(window).scale(.attendance(.year))
        let first = year.middle(of: Int(year.pose.firstWeek)) - year.width / 2
        for letter in letters(.attendance(.year), in: window) {
            #expect(abs(letter.room.middle - first + 20) < 1e-9)
        }
        // In the column of a window they stand as on a phone.
        let column = letters(.attendance(.week), in: Size(width: 440, height: 700))
        #expect(column.first?.room.middle == 11)
    }

    @Test(arguments: [page, sheet])
    func `the strip fades over 44 at both edges, and behind the letters it has gone`(
        window: Size
    ) {
        func ends(_ open: Place.Open?) -> [[Double]] {
            FramePicture(scale: Room.window(window).scale(open)).fades.map(\.ends)
        }
        let width = window.width
        #expect(ends(nil) == [[0, 44], [width, width - 44]])
        #expect(ends(.attendance(.week)) == [[26.4, 44], [width, width - 44]])
        #expect(ends(.hours(.year)).isEmpty)
    }
}
