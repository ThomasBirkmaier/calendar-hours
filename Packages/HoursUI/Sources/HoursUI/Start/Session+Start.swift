public import Foundation
import HoursCore
import HoursDevice

extension Session {
    /// The storage that the app and its widgets share.
    private static let group = "group.com.thomasbirkmaier.calendar-hours"
    /// The seconds from the start of a day to its noon.
    private static let noon = 43_200.0

    /// Creates a session whose day is that of a clock.
    private convenience init(
        source: any CalendarSource,
        settings: SettingsStore,
        meter: StripMeter?,
        time: @escaping @Sendable () -> Date,
    ) {
        let today = DayClock(timeZone: .current).day(of: time())
        let week = Period(.week, containing: today)
        let model = HoursModel(source: source, settings: settings, period: week, now: time)
        self.init(
            model: model,
            settings: settings,
            locale: .current,
            now: { .now },
            meter: meter,
        )
    }

    /// Creates the session of a start of the app.
    ///
    /// - Parameter bundle: The app, whose `Info.plist` says whether the build takes options.
    /// - Returns: The session, which reads nothing before `follow` runs.
    public static func start(_ bundle: Bundle = .main) -> Session {
        let options = StartOptions(
            { UserDefaults.standard.string(forKey: $0) },
            isAllowed: bundle.object(forInfoDictionaryKey: "TakesStartOptions") as? String == "YES",
        )
        let meter = options.measures ? StripMeter() : nil
        return options.inventedDay.flatMap { try? invented(on: $0, meter: meter) }
            ?? onDevice(meter: meter)
    }

    /// Creates the session with the calendars and the settings of the device.
    private static func onDevice(meter: StripMeter?) -> Session {
        let settings = SettingsStore(
            device: UserDefaults(suiteName: group) ?? .standard,
            account: NSUbiquitousKeyValueStore.default,
        )
        return Session(source: EventKitSource.shared, settings: settings, meter: meter) { .now }
    }

    /// Creates a session with invented calendars in which it stays noon of a day.
    ///
    /// - Throws: An error when the invented settings are not allowed or cannot be written.
    static func invented(on today: Day, meter: StripMeter?) throws -> Session {
        let settings = SettingsStore(
            device: try InventedStorage(InventedSource.settings(today: today)),
            account: try InventedStorage(),
        )
        let time = DayClock(timeZone: .current).start(of: today) + noon
        let source = InventedSource(today: today)
        return Session(source: source, settings: settings, meter: meter) { time }
    }
}
