import Testing

@testable import HoursUI

@Suite("How the strip runs on after a hand")
struct GlideTests {
    @Test
    func `a glide sets out with the speed of the hand and ends at its goal`() throws {
        let glide = Glide(from: 100, to: 440, push: 1_000)
        let first = try #require(glide.offset(after: 0.001))
        #expect(abs(first - 101) < 0.01)
        let later = try #require(glide.offset(after: 0.34))
        #expect(abs(later - (440 - 340 * 0.36788)) < 0.01)
        #expect(glide.offset(after: 4) == nil)
    }

    @Test
    func `a glide only gets slower and never goes beyond its goal`() {
        let glide = Glide(from: 0, to: -900, push: -2_000)
        let places = (0...40).compactMap { glide.offset(after: Double($0) / 20) }
        let ways = zip(places, places.dropFirst()).map { $0 - $1 }
        #expect(places.count > 30 && places.allSatisfy { $0 > -900 })
        #expect(ways.allSatisfy { $0 > 0 } && zip(ways, ways.dropFirst()).allSatisfy(>))
    }

    @Test(arguments: [(0.0, 0.16), (-300.0, 0.16), (5_000.0, 0.16), (10.0, 0.55), (50.0, 0.5)])
    func `a glide is neither hasty nor lame`(push: Double, time: Double) throws {
        let glide = Glide(from: 0, to: 25, push: push)
        let place = try #require(glide.offset(after: time))
        #expect(abs(place - 25 * (1 - 0.36788)) < 0.01)
    }

    @Test
    func `there is no way to where the strip already is`() {
        #expect(Glide(from: 7, to: 7, push: 0).offset(after: 0) == nil)
    }
}
