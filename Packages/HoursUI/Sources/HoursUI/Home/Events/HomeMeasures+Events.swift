extension HomeMeasures {
    /// Returns how much is seen of a row of the titles behind a calendar or the work, from 0 to 1.
    ///
    /// - Parameter row: The number of the row, counted from 0 at the top of the list. An event has
    ///   one as well.
    /// - Returns: The strength on the way on which the titles open or close.
    func strengthOfEvent(_ row: Int) -> Double {
        let wait = EventDesign.apart * Double(min(row, EventDesign.lastApart))
        let comes = EventDesign.comes
        return events.part(of: (comes.lowerBound + wait)...(comes.upperBound + wait))
    }
}
