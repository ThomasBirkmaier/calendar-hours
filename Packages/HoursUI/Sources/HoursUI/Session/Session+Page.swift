import Foundation
import HoursCore
import HoursDevice
import HoursScreen

extension Session {
    /// Whether the app may read the calendars, so that there are weeks to show.
    var hasAccess: Bool { facts.access == .granted }

    /// The strip as VoiceOver offers it.
    var strip: StripValue { StripValue(screen.place, facts, formats) }

    /// What the app says without calendar access, or nil when it may read the calendars.
    var missingAccess: NoAccessPage? {
        guard !hasAccess, case .noAccess(let page) = page(at: restsFrom) else { return nil }
        return page
    }

    /// Returns what the home screen says at a moment.
    ///
    /// While the strip runs, it tells of the week that is then under the cursor.
    func page(at moment: Date) -> HomePage {
        let shown = ShownSettings(
            settings.document,
            SettingsMemory(),
            on: screen,
            facts,
            at: moment,
        )
        return HomePage(screen, at: moment, shown, facts, formats)
    }

    /// Returns the figures of the home screen at a moment, or nil without calendar access.
    func figures(at moment: Date) -> HomeFigures? {
        if case .figures(let figures) = page(at: moment) { figures } else { nil }
    }
}
