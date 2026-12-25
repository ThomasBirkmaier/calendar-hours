import HoursCore
import Testing

@testable import HoursScreen

/// The edges, the letters and the grid of the strip in a window.
struct WideStripTests {
    private static let page = Size(width: 860, height: 600)
    private static let sheet = Size(width: 1_120, height: 720)

    /// The strip with the ordinary days of this autumn.
    private var picture: StripPicture {
        var scenario = Scenario()
        scenario.addOrdinaryDays(Day(3, 8, 2_026)...Day(27, 11, 2_026))
        return scenario.picture
    }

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

    @Test(arguments: [Size(width: 440, height: 600), page, Size(width: 2_560, height: 1_400)])
    func `a day of the grid keeps its corners in a low window and is no pill`(window: Size) {
        for unit in [Period.Unit.week, .month, .year] {
            let marks = picture.marks(on: Room.window(window).scale(.attendance(unit)))
            let days = marks.filter { $0.block != nil && $0.tone == .siteAway }
            #expect(days.count > 20)
            for day in days {
                let (box, corner) = (day.block, day.corners?.upper ?? 0)
                let (width, height) = (box?.width ?? 0, box?.height ?? 0)
                let most = min(9, width / 3, height / 2.8)
                // The edges of a day lie between two pixels, its corner does not.
                #expect(abs(corner - most) < 0.4)
            }
        }
        // The days of a phone are never so low, so their corner goes by their width alone.
        let phone = Room(size: Size(width: 402, height: 640)).scale(.attendance(.week))
        let corners = picture.marks(on: phone).compactMap(\.corners?.upper)
        #expect(corners.contains(9))
    }

    @Test
    func `the target line has two pixels of a window, and four of a phone`() {
        let today = Day(14, 10, 2_026)
        let week = WeekColumn.of([(8, .onSite)])
        let strip = StripPicture([Weeks.number(of: today): week], today: today)
        let phone = Room(size: Size(width: 402, height: 778), density: 3)
        let rooms = [(Room.window(Self.page), 1), (.window(440), 1), (phone, 4.0 / 3)]
        for (room, width) in rooms {
            let scale = room.scale(nil)
            let marks = strip.marks(on: scale)
            let gap = marks.firstIndex { $0.tone == .open && $0.weight == 4 } ?? 0
            #expect(abs((marks[gap + 1].weight ?? 0) - width) < 1e-9)
            // The hairline of the cursor ends in the middle of this line, where its ring stands.
            let ring = strip.runner(on: scale, isBent: false).cursor.first { $0.dot != nil }
            #expect(ring?.dot?.top == marks[gap + 1].line.first?.top)
        }
    }
}
