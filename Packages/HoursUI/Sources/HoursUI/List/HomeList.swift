import HoursCore
import HoursScreen
import SwiftUI

/// The home screen as a list that scrolls, for texts for which the picture has no room.
///
/// It says the same as the picture. What the figures need stands above them, and the
/// notices below.
struct HomeList: View {
    /// What the home screen says.
    let figures: HomeFigures
    /// The length of time by which the buttons go on.
    let unit: Period.Unit
    /// What the strip would be, if there were room for it.
    let strip: StripValue
    /// How the device writes numbers.
    let formats: Formats
    /// Does what a tap asks for.
    let take: (Tap) -> Void
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    /// The days behind the rate that is open, or none.
    private var attendance: [AttendanceDay] {
        if case .attendance(let page) = figures.opened { page.days.content ?? [] } else { [] }
    }

    /// The sentence whose question is open, or nil.
    private var openSentence: SettingsSentence.ID? {
        figures.settingsPage?.sentences.first { $0.openWord != nil }?.id
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                content
            }
            .task(id: openSentence) {
                if let openSentence { await bringIntoView(openSentence, reader) }
            }
        }
        // The settings stand at the top, so the list begins anew when they open or close.
        .id(figures.settingsPage != nil)
        .safeAreaBar(edge: .bottom) { ListEdge() }
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .contentMargins(.bottom, ListDesign.foot - ListDesign.edge, for: .scrollContent)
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
            if let others = figures.others, others.work != nil || !others.all.isEmpty {
                ListLine()
                OthersGroup(others: others, opened: figures.opened, take: take)
            }
            ListLine()
            TimeSteps(name: figures.name(of: unit).title, strip: strip, take: take)
            if !figures.notices.isEmpty {
                ListLine()
                NoticeLines(notices: figures.notices, take: take)
            }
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
    var month: some View { period(figures.month, .month) }
    /// The year with what is open of it.
    var year: some View { period(figures.year, .year) }

    /// Scrolls to a sentence once its question has unfolded, because there is room only then.
    private func bringIntoView(
        _ sentence: SettingsSentence.ID,
        _ reader: ScrollViewProxy,
    ) async {
        typealias Design = SettingsDesign.Question
        guard (try? await Task.sleep(for: .seconds(Design.unfolds))) != nil else { return }
        withAnimation(reducesMotion ? nil : .easeInOut(duration: Design.scrolls)) {
            reader.scrollTo(SentencePlace(sentence: sentence), anchor: .top)
        }
    }

    @ViewBuilder
    private func period(_ row: PeriodRow, _ length: Period.Unit) -> some View {
        // The work of a month or a year opens below its weeks or months, which stay.
        let isOpen = row.hours.isOpen || length == unit && figures.others?.work?.isOpen == true
        PeriodGroup(
            row: row,
            rateTitle: figures.week.rateTitle,
            parts: isOpen ? figures.parts?.content ?? [] : [],
            attendance: attendance,
            take: take,
        )
    }
}
