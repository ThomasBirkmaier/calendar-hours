import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What lies in front of what on the strip, and that nothing of it is missing.
struct StripLayersTests {
    private static let format = DateFormat(locale: Locale(identifier: "en_GB"))

    private let today = Day(14, 10, 2_026)
    private var present: Int { Weeks.number(of: today) }

    /// Draws a present week of five days on site, which the target crosses.
    private var picture: StripPicture {
        let week = WeekColumn.of([
            (8, .onSite), (8, .home), (8, .onSite), (8, .home), (8, .home),
        ])
        return StripPicture([present: week], today: today, dates: Self.format)
    }

    /// Returns the marks that take something away, each with the place where it lies.
    private func gaps(_ marks: [Mark]) -> [(index: Int, mark: Mark)] {
        marks.enumerated().filter { $0.element.tone == .open }.map { ($0.offset, $0.element) }
    }

    @Test(arguments: [false, true])
    func `the target lies in front of the days and opens them around itself`(isOnGlass: Bool) {
        let scale = StripScale(.resting(on: today))
        let marks =
            isOnGlass
            ? picture.runner(on: scale, isBent: false).marks : picture.marks(on: scale).dropLast()
        let days = marks.lastIndex { $0.block != nil } ?? .max
        let gap = marks.firstIndex { $0.tone == .open && $0.weight == 4 } ?? 0
        let line = marks.firstIndex { $0.weight == Pixels.sharpest.width(Design.Line.target) } ?? 0
        #expect(days < gap && gap + 1 == line)
        #expect(marks.count { $0.block != nil } == 5)
    }

    @Test
    func `the space around the cursor lies in front of everything else in the glass`() {
        let scale = StripScale(.resting(on: today))
        let marks = picture.runner(on: scale).marks
        let gaps = gaps(marks).suffix(2)
        #expect(gaps.map(\.index) == [marks.count - 2, marks.count - 1])
        // Along the hairline and around its ring.
        #expect(gaps.first?.mark.line.first?.left == gaps.first?.mark.line.last?.left)
        #expect(gaps.last?.mark.radius == 6.2)
    }

    @Test
    func `the strip marks the present week in red while a month is open and another one is read`() {
        func red(_ pose: Pose) -> [Mark] {
            picture.marks(on: StripScale(pose)).filter { $0.tone == .now }
        }
        let month = Pose.resting(.hours(.month), on: today)
        let marks = red(month.with(.week, month.week + 2))
        #expect(marks.map(\.weight) == [Pixels.sharpest.width(Design.Line.now)])
        #expect(marks.first?.line.map(\.top) == [570, 576])
        #expect(red(month).isEmpty)
    }

    @Test(arguments: [nil, Place.Open.hours(.month), .hours(.year), .attendance(.month)])
    func `at rest nothing of the weeks in the glass is pale`(open: Place.Open?) {
        let scale = StripScale(.resting(open, on: today))
        let days = picture.runner(on: scale, isBent: false).marks
            .filter { $0.block != nil || $0.dot != nil }
        #expect(days.count >= 2 && days.allSatisfy { $0.opacity == 1 })
    }
}
