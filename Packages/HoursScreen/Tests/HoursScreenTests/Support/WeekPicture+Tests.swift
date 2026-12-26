@testable import HoursScreen

extension WeekPicture {
    /// Draws the week while no event of it is read.
    func drawing(
        _ pose: Pose,
        in room: Room,
        _ note: WeekPage.Note?,
        width: @escaping (String, TextStyle) -> Double,
    ) -> WeekDrawing {
        drawing(pose, in: room, note, reading: nil, width: width)
    }
}
