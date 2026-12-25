import HoursCore
import HoursScreen
import SwiftUI

/// The home screen as a list that scrolls, for texts for which the picture has no room.
///
/// It says the same as the picture. What needs an answer stands above everything else.
struct HomeList: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The length of time by which the buttons go on.
    let unit: Period.Unit
    /// How the device writes numbers.
    let formats: Formats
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
        // The settings stand at the top, so the list begins anew when they open or close.
        .id(figures.settingsPage != nil)
        .contentMargins(.bottom, ListDesign.foot, for: .scrollContent)
    }

    /// Everything in the list from the top to the bottom.
    var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let page = figures.settingsPage {
                SettingsLines(page: page, formats: formats, take: take)
                ListLine()
            }
            if case .cause(let cause) = figures.week.note {
                CauseLines(cause: cause, take: take)
                ListLine()
            }
            week
            ListLine()
            month
            ListLine()
            year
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

    /// The week with what is open of it.
    @ViewBuilder
    var week: some View {
        WeekGroup(
            week: figures.week,
            shownDay: figures.shownDay,
            attendance: attendance,
            take: take,
        )
    }
    /// The month with what is open of it.
    var month: some View { period(figures.month) }
    /// The year with what is open of it.
    var year: some View { period(figures.year) }

    @ViewBuilder
    private func period(_ row: PeriodRow) -> some View {
        PeriodGroup(
            row: row,
            rateTitle: figures.week.rateTitle,
            parts: figures.parts?.content ?? [],
            attendance: attendance,
            take: take,
        )
    }
}
