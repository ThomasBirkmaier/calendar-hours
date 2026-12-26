import Testing

@testable import HoursScreen

struct WeekChangeTests {
    private typealias Seen = WeekChange.Seen

    @Test
    func `on a week only this one is seen`() {
        let change = WeekChange(at: 80)
        #expect(change.part == 0 && change.last == 1 && change.next == 0)
        let before = WeekChange(at: 79.9999)
        #expect(before.part > 0.999 && before.last == 0 && before.next > 0.999)
    }

    @Test
    func `the last week is gone before the next one comes`() {
        for step in 0...100 {
            let change = WeekChange(at: 80 + Double(step) / 100)
            #expect(change.last == 0 || change.next == 0)
        }
        let middle = WeekChange(at: 80.5)
        #expect(abs(middle.part - 0.5) < 1e-9 && middle.last == 0 && middle.next == 0)
    }

    @Test
    func `what both weeks have stays, and everything else comes or goes`() {
        let change = WeekChange(at: 80.225)
        let same = [Seen(value: "M", part: 1)]
        let other = [Seen(value: "T", part: 1)]
        #expect(change.seen(same, same).map(\.part) == [1])
        #expect(change.seen(same, other).map(\.value) == ["M"])
        #expect(abs((change.seen(same, []).first?.part ?? 0) - 0.5) < 1e-9)
        #expect(change.seen([], same).isEmpty)
        #expect(change.seen(2.0, 4.0) { ($0 + $1) / 2 }.map(\.value) == [3])
    }

    /// Both weeks can themselves be on the way from one arrangement to the next.
    @Test
    func `of what one of the weeks has only in part, this part stays and the rest comes or goes`() {
        let change = WeekChange(part: 0.5, last: 0.5, next: 0)
        #expect(change.seen(1, 0.25) == 0.625 && change.seen(0.25, 1) == 0.25)
        let last = [Seen(value: 10.0, part: 1), Seen(value: 50, part: 1)]
        let seen = change.seen(last, [Seen(value: 20.0, part: 0.25)]) { one, other in
            abs(one - other) < 20 ? (one + other) / 2 : nil
        }
        #expect(seen.map(\.value) == [15, 10, 50] && seen.map(\.part) == [0.25, 0.375, 0.5])
    }
}
