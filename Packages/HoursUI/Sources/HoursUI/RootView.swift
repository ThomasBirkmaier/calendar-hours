import HoursCore
public import HoursDevice
public import SwiftUI

/// The first view of the app: its name, and whether it may read the calendars.
public struct RootView: View {
    private let source: any CalendarSource
    @State
    private var access: CalendarAccess?

    /// The content of the view.
    public var body: some View {
        VStack {
            Text("Calendar Hours")
            if let access {
                Text(access.text)
            }
        }
        .task {
            for await _ in source.changes() {
                access = source.access
            }
        }
    }

    /// Creates the view.
    ///
    /// - Parameter source: The calendars whose access it names.
    public init(source: any CalendarSource) {
        self.source = source
    }
}
