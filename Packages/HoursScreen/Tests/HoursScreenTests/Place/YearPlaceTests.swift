import HoursCore
import Testing

@testable import HoursScreen

struct YearPlaceTests {
    @Test(arguments: 1_990...2_060)
    func `on a year the strip shows all weeks that touch it`(year: Int) {
        let weeks = Stretch(Weeks.touching(Period(.year, containing: Day(1, 7, year))))
        let place = YearPlace(years: Double(year))
        #expect(place.weeks == weeks && place.isWhole)
        #expect(abs(YearPlace(weeks).years - Double(year)) < 1e-9)
        #expect(place.nearest == Period(.year, containing: Day(1, 7, year)))
    }

    @Test(arguments: [2_020, 2_026, 2_027, 2_032], [0.01, 0.3, 0.5, 0.9, 0.999])
    func `every place between two years can be told from the weeks that are seen there`(
        year: Int,
        way: Double,
    ) {
        let place = YearPlace(years: Double(year) + way)
        #expect(abs(YearPlace(place.weeks).years - place.years) < 1e-9 && !place.isWhole)
        let years = [year, year + 1].map { Period(.year, containing: Day(1, 7, $0)) }
        #expect(place.neighbours == years)
        #expect(place.nearest == place.neighbours[way < 0.5 ? 0 : 1])
    }

    @Test(arguments: [-700.0, -52, -0.4, 0, 13, 53, 1_000])
    func `the strip goes on by weeks, however long the years are`(weeks: Double) {
        let place = YearPlace(years: 2_026.4)
        let goal = place.advanced(by: weeks)
        #expect(abs(place.distance(to: goal) - weeks) < 1e-6)
        #expect(abs(goal.distance(to: place) + weeks) < 1e-6)
    }
}
