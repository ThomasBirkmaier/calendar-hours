import HoursCore
import Testing

@testable import HoursScreen

struct TickPictureTests {
    private static let present = Weeks.number(of: Day(14, 10, 2_026))
    /// The weeks from 28 September to 2 November 2026.
    private static let weeks = present - 2...present + 3

    /// Returns the marks that are seen, from left to right.
    private func ticks(_ pose: Pose, _ weeks: ClosedRange<Int> = Self.weeks) -> [Mark] {
        TickPicture(scale: StripScale(pose))
            .marks(of: weeks)
            .filter { $0.opacity > 0 }
            .sorted { ($0.line.first?.left ?? 0) < ($1.line.first?.left ?? 0) }
    }

    /// Returns how far lines reach below the line of the columns.
    private func lengths(_ marks: [Mark]) -> [Double] {
        marks.compactMap(\.line.last?.top).map { $0 - 570 }
    }

    @Test
    func `a line hangs down where each week and each day begins`() {
        let ticks = ticks(.resting(), Self.present...Self.present)
        #expect(lengths(ticks) == [6, 3, 3, 3, 3, 3, 3])
        let places = ticks.compactMap(\.line.first)
        #expect(places.map(\.left) == [192, 200, 208, 216, 224, 232, 240])
        #expect(places.allSatisfy { $0.top == 570 })
        #expect(ticks.allSatisfy { $0.tone == .edge && $0.opacity == 1 && $0.weight == 0.333 })
    }

    @Test
    func `the scale thins out with the weeks and is gone in a year`() {
        let month = ticks(.resting(.hours(.month)), Self.present...Self.present)
        #expect(month.map { ($0.opacity * 100).rounded() } == [100, 54, 54, 54, 54, 54, 54])
        let narrow = ticks(.resting(.hours(.month)).with(.zoom, 2.2))
        #expect(!narrow.isEmpty && lengths(narrow).allSatisfy { $0 == 6 })
        #expect(narrow.allSatisfy { $0.opacity < 1 })
        #expect(ticks(.resting(.hours(.year))).isEmpty)
    }

    @Test
    func `a long line stands before the first week of a month unless a frame does`() {
        func months(_ pose: Pose) -> [Double] {
            let many = Self.weeks.lowerBound - 5...Self.weeks.upperBound + 5
            return ticks(pose, many).filter { lengths([$0]) == [43] }.map(\.opacity)
        }
        // From September to December, each before the week of its first Thursday.
        #expect(months(.resting()) == [1, 1, 1, 1])
        let place = ticks(.resting()).first { lengths([$0]) == [43] }?.line.first?.left
        #expect(place?.rounded() == 80)
        // The frame of October takes the place of its line and of that of November.
        #expect(months(.resting(.hours(.month))) == [1, 1])
        // On its way to November, the line of October comes back.
        let month = Pose.resting(.hours(.month))
        let half = months(month.with(.month, month.month + 0.7))
        #expect(half.map { ($0 * 100).rounded() } == [100, 50])
        #expect(months(month.with(.zoom, 2.2)).allSatisfy { $0 < 1 })
    }

    @Test
    func `the present week is marked while hours stand below the weeks and another one is read`() {
        func now(_ pose: Pose) -> Mark { TickPicture(scale: StripScale(pose)).now(Self.present) }
        let month = Pose.resting(.hours(.month))
        #expect(now(month).opacity == 0)
        let away = now(month.with(.week, month.week - 2))
        #expect(away.opacity == 1 && away.tone == .now && away.weight == 1.667)
        #expect(away.line.map(\.left) == [296, 296])
        #expect(lengths([away]) == [6])
        let other = Double(Self.present) - 2
        #expect(now(Pose.resting().with(.week, other)).opacity == 0)
        #expect(now(Pose.resting(.hours(.year)).with(.week, other)).opacity == 0)
        // It comes when the cursor leaves the week, still below the glass.
        #expect(now(month.with(.week, month.week - 0.49)).opacity == 0)
        #expect(now(month.with(.week, month.week - 0.51)).opacity == 1)
    }

    @Test
    func `the mark of the present week is there or not and never pale`() {
        let away = Pose.resting().with(.week, Double(Self.present) - 2)
        for step in 0...500 {
            let pose = away.with(.zoom, Double(step) / 100)
            let mark = TickPicture(scale: StripScale(pose)).now(Self.present)
            // As soon as the date of this week is no longer red, and until a year is read.
            #expect(mark.opacity == (pose.unit == .month ? 1 : 0))
        }
    }
}
