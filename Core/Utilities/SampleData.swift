import Foundation

enum SampleData {
    static var sports: [Sport] {
        let calendar = Calendar.current
        let now = Date()
        return [
            Sport(
                id: "1",
                name: "Football",
                events: [
                    Event(id: "e1", title: "League Final", subtitle: "City Stadium", startDate: calendar.date(byAdding: .hour, value: 2, to: now)!),
                    Event(id: "e2", title: "Cup Semi-final", subtitle: "National Arena", startDate: calendar.date(byAdding: .day, value: 1, to: now)!),
                    Event(id: "e3", title: "Friendly Match", subtitle: "Local Ground", startDate: calendar.date(byAdding: .minute, value: 45, to: now)!)
                ]
            ),
            Sport(
                id: "2",
                name: "Basketball",
                events: [
                    Event(id: "e4", title: "Playoffs Game 1", subtitle: "Indoor Arena", startDate: calendar.date(byAdding: .hour, value: 5, to: now)!),
                    Event(id: "e5", title: "Championship", subtitle: "Main Court", startDate: calendar.date(byAdding: .day, value: 3, to: now)!)
                ]
            ),
            Sport(
                id: "3",
                name: "Tennis",
                events: [
                    Event(id: "e6", title: "Quarter Final", subtitle: "Centre Court", startDate: calendar.date(byAdding: .day, value: 2, to: now)!)
                ]
            )
        ]
    }
}
