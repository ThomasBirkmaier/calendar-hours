import Foundation
import HoursDevice
import HoursScreen

extension Session {
    /// The strip as VoiceOver offers it, or nil without calendar access.
    var strip: StripValue? { figures(at: restsFrom)?.strip }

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
