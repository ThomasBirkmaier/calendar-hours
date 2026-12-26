import Testing

@testable import HoursUI

@MainActor
@Suite("The places with rows near them")
struct RowWatchTests {
    @Test
    func `the beginning of a way has rows until it ends`() {
        let watch = RowWatch()
        watch.pass(20)
        #expect(watch.places == [20] && watch.start == 20)
        let way = watch.go(to: 5)
        #expect(watch.places == [5, 20] && watch.start == 20)
        // A finger can move the list on the way.
        watch.pass(9)
        #expect(watch.places == [9, 20] && watch.start == 20)
        watch.arrive(from: way)
        #expect(watch.places == [9] && watch.start == 9)
    }

    @Test
    func `the list has gone on once a row has left it at the top`() {
        let watch = RowWatch()
        #expect(!watch.hasGoneOn)
        watch.pass(1)
        #expect(watch.hasGoneOn)
        watch.pass(0)
        #expect(!watch.hasGoneOn)
    }

    @Test
    func `an earlier way that ends takes no rows from a later one`() {
        let watch = RowWatch()
        let first = watch.go(to: 8)
        let second = watch.go(to: 30)
        watch.arrive(from: first)
        #expect(watch.places == [30, 0, 8] && watch.start == 0)
        watch.arrive(from: second)
        #expect(watch.places == [30] && watch.start == 30)
    }
}
