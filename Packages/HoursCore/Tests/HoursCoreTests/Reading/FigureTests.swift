import HoursCore
import Testing

@Suite("One table says which calendars a figure needs")
struct FigureTests {
    /// The figures that a missing calendar with the role leaves as they are.
    private static let certain: [CalendarRole: [Figure]] = [
        .work: [],
        .vacation: [.actualHours, .timeWithCommute],
        .holidays: [.actualHours, .timeWithCommute],
        .commute: [.actualHours, .targetHours],
    ]

    private var scenario = Scenario()

    init() {
        scenario.assign(.commute, to: Scenario.commute)
    }

    /// Returns the figures that nothing withholds, because all their calendars are there.
    private func known() -> [Figure] {
        Figure.allCases.filter(scenario.rules.knows)
    }

    @Test(arguments: CalendarRole.allCases)
    mutating func `a missing calendar withholds the figures that need its role`(
        role: CalendarRole
    ) {
        #expect(known() == Figure.allCases)
        scenario.removeCalendar(CalendarID(role.rawValue))
        #expect(known() == Self.certain[role])
    }

    @Test
    mutating func `without a chosen work calendar nothing is known`() {
        scenario.assign(nil, to: Scenario.work)
        #expect(known().isEmpty)
    }

    @Test(arguments: CalendarRole.allCases)
    func `a cause withholds a figure with the calendars that this figure needs`(
        role: CalendarRole
    ) {
        let missing = CalendarDescription(title: "Missing", account: "Cloud")
        let cause = Cause.missingCalendars([missing: role])
        for figure in Figure.allCases {
            let isCertain = Self.certain[role, default: []].contains(figure)
            #expect(cause.of(figure) == (isCertain ? nil : cause))
        }
    }

    @Test
    func `of several missing calendars a figure names its own ones`() {
        let office = CalendarDescription(title: "Office", account: "Cloud")
        let away = CalendarDescription(title: "Away", account: "Cloud")
        let car = CalendarDescription(title: "Car", account: "Cloud")
        let cause = Cause.missingCalendars([office: .work, away: .vacation, car: .commute])
        #expect(cause.of(.actualHours) == .missingCalendars([office: .work]))
        #expect(cause.of(.targetHours) == .missingCalendars([office: .work, away: .vacation]))
        #expect(cause.of(.timeWithCommute) == .missingCalendars([office: .work, car: .commute]))
        #expect(cause.of(.attendance) == cause)
    }

    @Test(arguments: [Cause.accessUndecided, .accessDenied, .noWorkCalendar])
    func `every other cause withholds all figures`(cause: Cause) {
        #expect(Figure.allCases.allSatisfy { cause.of($0) == cause })
    }
}
