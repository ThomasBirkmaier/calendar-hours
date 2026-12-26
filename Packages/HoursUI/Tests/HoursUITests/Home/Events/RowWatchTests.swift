import Testing

@testable import HoursUI

@MainActor
@Suite("The places with rows near them")
struct RowWatchTests {
    @Test
    func `both ends of a way have rows until it ends`() {
        let watch = RowWatch()
        watch.pass(20)
        let way = watch.go(to: 5)
        watch.pass(5)
        #expect(watch.places == [5, 20, 5])
        watch.arrive(from: way)
        #expect(watch.places == [5])
    }

    @Test
    func `an earlier way that ends takes no rows from a later one`() {
        let watch = RowWatch()
        let first = watch.go(to: 8)
        watch.pass(8)
        let second = watch.go(to: 30)
        watch.arrive(from: first)
        #expect(watch.places == [8, 8, 30])
        watch.arrive(from: second)
        #expect(watch.places == [8])
    }
}
