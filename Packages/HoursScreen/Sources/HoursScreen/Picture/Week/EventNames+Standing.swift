extension EventNames {
    /// Creates the names for days that always stand, each of them by itself.
    ///
    /// What lies between two blocks holds one name beside a block. The next one finds only what is
    /// left of it.
    init(standing days: [DayTimes], on scale: TimeScale, _ ruler: Ruler) {
        names = days.map { Self.names(of: $0, on: scale, ruler) }
    }

    private static func names(
        of day: DayTimes,
        on scale: TimeScale,
        _ ruler: Ruler,
    ) -> [EventName?] {
        // The work comes first, as in the times of the day, and then the ways there and back.
        let places = day.times.map(scale.places)
        let order = places.indices.sorted { places[$0].lowerBound < places[$1].lowerBound }
        var names = [EventName?](repeating: nil, count: day.blocks.count)
        var start = scale.places.lowerBound
        for (number, index) in order.enumerated() {
            let place = places[index]
            let next = order.dropFirst(number + 1).first.map { places[$0].lowerBound }
            let end = max(next ?? scale.places.upperBound, place.upperBound)
            var room = place
            if day.blocks.indices.contains(index) {
                let free = min(start, place.lowerBound)...end
                names[index] = EventName(day.blocks[index], in: place, amid: free, ruler)
                room = names[index]?.room(beside: place) ?? place
            }
            start = max(start, room.upperBound)
        }
        return names
    }
}
