import HoursCore
import Testing

@testable import HoursScreen

/// The name and the hours of a month and of a year in one line, with letters of 0.6 of their size.
struct PeriodSpaceTests {
    private let scenario = Scenario()

    /// Returns the names of a September and its year before hours with a width.
    private func titles(_ hours: Double, in room: Room, _ pose: Pose) -> [String] {
        let day = Day(16, 9, 2_026)
        return [Period.Unit.month, .year]
            .map { unit in
                room.space(pose, of: unit)
                    .title(
                        of: scenario.row(unit, of: day),
                        before: hours,
                        width: Ruler.width(of:_:),
                    )
            }
    }

    @Test
    func `side by side a long name gets short before it comes too near to the hours`() {
        let room = Room.window(860)
        let pose = Pose.resting(in: .page)
        let (row, columns) = (room.heights(pose).month, room.columns(pose, of: .month))
        // “September” has nine letters.
        let most = columns.hours - columns.left - 28 - 9 * row.nameSize * 0.6
        #expect(titles(most - 0.01, in: room, pose) == ["September", "2026"])
        #expect(titles(most + 0.01, in: room, pose) == ["Sep", "2026"])
        #expect(room.space(pose, of: .month).choosesForms)
    }

    @Test
    func `in the column and on the sheet the whole name stands`() {
        let column = titles(200, in: .window(440), .resting())
        #expect(column == ["September", "2026"] && titles(200, in: .usual, .resting()) == column)
        #expect(titles(400, in: .window(1_120), .resting(in: .sheet)) == column)
        #expect(!Room.usual.space(.resting(), of: .month).choosesForms)
    }

    @Test
    func `on the way to the column the whole name comes once the hours stand below it`() {
        let (room, open) = (Room.window(664), Pose.resting(.attendance(.week)))
        for page in stride(from: 0, through: 1, by: 0.02) {
            let isShort = titles(180, in: room, open.with(.page, page))[0] == "Sep"
            // They stand there from 0.42 of the way of the days on site on.
            #expect(isShort == (page > 0.58), "\(page)")
        }
    }

    @Test(arguments: Array(stride(from: 664.0, through: 1_023, by: 24)), [120.0, 170, 220, 300])
    func `the hours get smaller where even the short name would come too near`(
        width: Double,
        hours: Double,
    ) {
        let (room, pose) = (Room.window(width), Pose.resting(in: .page))
        for unit in [Period.Unit.month, .year] {
            let row = scenario.row(unit, of: Day(16, 9, 2_026))
            let size = room.space(pose, of: unit)
                .size(ofHours: hours, behind: row, width: Ruler.width(of:_:))
            let (columns, name) = (room.columns(pose, of: unit), row.name.shortTitle)
            let style = TextStyle(size: room.heights(pose).month.nameSize, weight: .semibold)
            let left = columns.hours - hours * size - columns.left - Ruler.width(of: name, style)
            #expect(size <= 1 && (abs(left - 28) < 1e-9 || (size == 1 && left > 28)))
        }
    }

    @Test
    func `the days of which a rate is made go before they have to get narrow`() {
        let open = Pose.resting(.attendance(.month))
        let seen = { (page: Double) in
            Room.window(664).space(open.with(.page, page), of: .month).split
        }
        #expect(seen(0) == 1 && seen(0.25) == 0 && seen(1) == 0)
        #expect(seen(0.1) > seen(0.2) && seen(0.2) > 0)
    }

    @Test
    func `in the column and on the sheet the hours keep their size`() {
        let row = scenario.row(.year)
        for pose in [Pose.resting(), .resting(.attendance(.year)), .resting(in: .sheet)] {
            let room = Room.window(pose.sheet > 0 ? 1_120 : 664)
            let space = room.space(pose, of: .year)
            #expect(space.size(ofHours: 900, behind: row, width: Ruler.width(of:_:)) == 1)
        }
        // While the days on site open they go below the name, and with that to their size.
        let sizes = (0...50)
            .map { step in
                let pose = Pose.resting(.attendance(.year)).with(.page, Double(step) / 50)
                let space = Room.window(664).space(pose, of: .year)
                return space.size(ofHours: 280, behind: row, width: Ruler.width(of:_:))
            }
        #expect(sizes[0] == 1 && sizes[50] < 0.9)
        #expect(zip(sizes, sizes.dropFirst()).allSatisfy { $0 >= $1 && $0 - $1 < 0.03 })
    }
}
