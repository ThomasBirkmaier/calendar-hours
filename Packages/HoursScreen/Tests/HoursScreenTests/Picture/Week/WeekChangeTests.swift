import Testing

@testable import HoursScreen

struct WeekChangeTests {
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
        let same = MeasuredText(text: "M", width: 10)
        let other = MeasuredText(text: "T", width: 9)
        #expect(change.seen(same, same).map(\.part) == [1])
        #expect(change.seen(same, other).map(\.value) == [same])
        #expect(abs((change.seen(same, nil).first?.part ?? 0) - 0.5) < 1e-9)
        #expect(change.seen(nil, same).isEmpty && change.seen(nil, nil).isEmpty)
        #expect(change.seen(2.0, 4.0) { ($0 + $1) / 2 }.map(\.value) == [3])
    }
}
