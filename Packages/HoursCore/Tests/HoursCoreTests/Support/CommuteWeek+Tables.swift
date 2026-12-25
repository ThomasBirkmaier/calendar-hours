import HoursCore

extension CommuteWeek {
    private static let workweek = Day.monday ... .friday

    /// Weeks with at least one commute event.
    static let commuting = [
        Self(
            testDescription: "there and back around a day with a break",
            figures: .init(actual: "8", withCommute: "9.5", onSite: [.monday], rate: "100"),
        ) { week in
            week.add("Project", on: .monday, at(8)..<at(12))
            week.add("Project", on: .monday, at(13)..<at(17))
            week.add("Train", on: .monday, at(7, 15)..<at(8), in: Scenario.commute)
            week.add("Train", on: .monday, at(17)..<at(17, 45), in: Scenario.commute)
        },
        Self(
            testDescription: "work that begins on the way",
            figures: .init(actual: "1.5", withCommute: "2", onSite: [.monday], rate: "100"),
        ) { week in
            week.add("Project", on: .monday, at(7, 30)..<at(9))
            week.addCommute(on: [.monday])
        },
        Self(
            testDescription: "a way inside of work",
            figures: .init(actual: "4", withCommute: "4", onSite: [.monday], rate: "100"),
        ) { week in
            week.add("Project", on: .monday, at(8)..<at(12))
            week.add("Train", on: .monday, at(9)..<at(10), in: Scenario.commute)
        },
        Self(
            testDescription: "two calendars of each role",
            figures: .init(actual: "4", withCommute: "5", onSite: [.monday], rate: "100"),
        ) { week in
            week.addCalendar(Scenario.secondWork, as: .work)
            week.addCalendar(Scenario.secondCommute, as: .commute)
            week.add("Project", on: .monday, at(8)..<at(10))
            week.add("Bookkeeping", on: .monday, at(9)..<at(12), in: Scenario.secondWork)
            week.addCommute(on: [.monday])
            week.add("Car", on: .monday, at(7, 30)..<at(8, 15), in: Scenario.secondCommute)
        },
        Self(
            testDescription: "a way without work",
            figures: .init(actual: "0", withCommute: "1", onSite: [.monday], rate: "100"),
        ) { $0.addCommute(on: [.monday]) },
        Self(
            testDescription: "a Saturday",
            figures: .init(actual: "3", withCommute: "4"),
        ) { week in
            week.add("Project", on: .saturday, at(9)..<at(12))
            week.add("Train", on: .saturday, at(8)..<at(9), in: Scenario.commute)
        },
        Self(
            testDescription: "work on a day of vacation",
            figures: .init(
                actual: "2",
                target: "32",
                withCommute: "3",
                onSite: [.wednesday],
                rate: "100",
            ),
        ) { week in
            week.addAllDay("Away", on: .wednesday ... .wednesday)
            week.add("Project", on: .wednesday, at(8)..<at(10))
            week.addCommute(on: [.wednesday])
        },
        Self(
            testDescription: "work that is planned for later in the week",
            figures: .init(
                actual: "16",
                withCommute: "17",
                onSite: [.monday],
                atHome: [.thursday],
                rate: "50",
            ),
        ) { week in
            week.add("Project", on: .monday, at(8)..<at(16))
            week.add("Project", on: .thursday, at(8)..<at(16))
            week.addCommute(on: [.monday])
        },
        Self(
            testDescription: "a way in the break",
            figures: .init(actual: "8", withCommute: "10.5", onSite: [.monday], rate: "100"),
        ) { week in
            week.add("Project", on: .monday, at(8)..<at(12))
            week.add("Project", on: .monday, at(13)..<at(17))
            week.addCommute(on: [.monday])
            week.add("Bus", on: .monday, at(12)..<at(12, 30), in: Scenario.commute)
            week.add("Train", on: .monday, at(17)..<at(18), in: Scenario.commute)
        },
        Self(
            testDescription: "a private trip that a train app writes there",
            figures: .init(
                actual: "40",
                withCommute: "42.5",
                onSite: [.friday],
                atHome: [.monday, .tuesday, .wednesday, .thursday],
                rate: "20",
            ),
        ) { week in
            for day in workweek { week.add("Project", on: day, at(8)..<at(16)) }
            week.add("Seaside", on: .friday, at(18)..<at(20, 30), in: Scenario.commute)
        },
        // The week is off as a whole. The page says so and leaves these 9 h out.
        Self(
            testDescription: "trips in a week of vacation",
            figures: .init(
                actual: "0",
                target: "0",
                withCommute: "9",
                onSite: [.monday],
                off: [.tuesday, .wednesday, .thursday, .friday],
                rate: "100",
            ),
        ) { week in
            week.addAllDay("Away", on: workweek)
            week.add("Seaside", on: .monday, at(9)..<at(12), in: Scenario.commute)
            week.add("Seaside", on: .saturday, at(10)..<at(16), in: Scenario.commute)
        },
        Self(
            testDescription: "work in a week of vacation",
            figures: .init(
                actual: "2",
                target: "0",
                withCommute: "3",
                onSite: [.wednesday],
                off: [.monday, .tuesday, .thursday, .friday],
                rate: "100",
            ),
        ) { week in
            week.addAllDay("Away", on: workweek)
            week.add("Project", on: .wednesday, at(8)..<at(10))
            week.addCommute(on: [.wednesday])
        },
        Self(
            testDescription: "a way on a sick day",
            figures: .init(
                actual: "32",
                target: "32",
                withCommute: "33",
                onSite: [.tuesday],
                atHome: [.monday, .wednesday, .thursday, .friday],
                rate: "20",
            ),
        ) { week in
            week.select("Sick", in: .sickness)
            week.addAllDay("Sick", on: .tuesday ... .tuesday, in: Scenario.work)
            for day in workweek where day != .tuesday {
                week.add("Project", on: day, at(8)..<at(16))
            }
            week.addCommute(on: [.tuesday])
        },
    ]

    /// Weeks with no commute event, though a calendar has the role.
    ///
    /// A cancelled one belongs here as well: the device never hands it on.
    static let notCommuting = [
        Self(
            testDescription: "a commute in the work calendar",
            figures: .init(actual: "1", atHome: [.monday], rate: "0"),
        ) { $0.add("Commute", on: .monday, at(7)..<at(8)) },
        Self(
            testDescription: "nothing but work",
            figures: .init(actual: "4", atHome: [.monday], rate: "0"),
        ) { $0.add("Project", on: .monday, at(8)..<at(12)) },
        Self(
            testDescription: "all-day events in the commute calendar",
            figures: .init(actual: "40", atHome: Array(workweek), rate: "0"),
        ) { week in
            for day in workweek { week.add("Project", on: day, at(8)..<at(16)) }
            week.addAllDay("Office", on: .monday ... .tuesday, in: Scenario.commute)
        },
    ]
}
