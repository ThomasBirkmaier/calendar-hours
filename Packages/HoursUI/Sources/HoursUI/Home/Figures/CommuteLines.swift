import HoursCore
import HoursScreen

/// The line below the hours of each period for the time with the commute.
struct CommuteLines: Equatable {
    /// How high it is where hours are open.
    let height: Double
    /// Where the words of the week, the month and the year stand.
    let week: CommutePlace
    let month: CommutePlace
    let year: CommutePlace

    /// Creates the lines in a room.
    init(in room: Room, _ pose: Pose) {
        height = room.heightOfCommute(onSite: pose.onSite)
        week = room.placeOfCommute(in: .week, pose)
        month = room.placeOfCommute(in: .month, pose)
        year = room.placeOfCommute(in: .year, pose)
    }
}
