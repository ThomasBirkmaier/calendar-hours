import HoursCore
import HoursScreen
import SwiftUI

/// The home screen as a list that scrolls, for texts for which the picture has no room.
///
/// It says the same as the picture, in the order in which VoiceOver speaks it.
struct HomeList: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The length of time by which the buttons go on.
    let unit: Period.Unit
    /// Does what a tap asks for.
    let take: (Tap) -> Void

    private var name: PeriodName {
        switch unit {
        case .week: figures.week.name
        case .month: figures.month.name
        case .year: figures.year.name
        }
    }
    /// The days behind the rate that is open, or none.
    private var attendance: [AttendanceDay] {
        if case .attendance(let page) = figures.opened { page.days.content ?? [] } else { [] }
    }

    var body: some View {
        ScrollView {
            content
        }
        .contentMargins(.bottom, ListDesign.foot, for: .scrollContent)
    }

    /// Everything in the list from the top to the bottom.
    var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            WeekGroup(
                week: figures.week,
                shownDay: figures.shownDay,
                attendance: attendance,
                take: take,
            )
            ForEach([figures.month, figures.year], id: \.hours.step) { row in
                ListLine()
                PeriodGroup(
                    row: row,
                    rateTitle: figures.week.rateTitle,
                    parts: figures.parts?.content ?? [],
                    attendance: attendance,
                    take: take,
                )
            }
            if let others = figures.others {
                ListLine()
                OthersGroup(others: others, opened: figures.opened, take: take)
            }
            ListLine()
            TimeSteps(name: name.title, take: take)
        }
        .padding(.horizontal, ListDesign.side)
        .fixedSize(horizontal: false, vertical: true)
    }
}
