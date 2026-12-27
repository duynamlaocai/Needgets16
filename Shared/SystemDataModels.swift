import Foundation

public struct CalendarEventItem: Codable, Identifiable, Equatable {
    public var id: String
    public var title: String
    public var startDate: Date
    public var isAllDay: Bool

    public var timeText: String {
        if isAllDay { return "Cả ngày" }
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: startDate)
    }
}

public struct HealthSnapshot: Codable, Equatable {
    public var steps: Int
    public var distanceKm: Double
    public var activeCalories: Int
    public var heartRateBPM: Int
    public var sleepHours: Double
    public var isAuthorized: Bool
    public var updatedAt: Date

    public static let empty = HealthSnapshot(
        steps: 0,
        distanceKm: 0,
        activeCalories: 0,
        heartRateBPM: 0,
        sleepHours: 0,
        isAuthorized: false,
        updatedAt: Date()
    )
}

public struct MusicSnapshot: Codable, Equatable {
    public var title: String
    public var artist: String
    public var isPlaying: Bool
    public var updatedAt: Date

    public static let empty = MusicSnapshot(
        title: "Chưa phát nhạc",
        artist: "Mở Apple Music để đồng bộ",
        isPlaying: false,
        updatedAt: Date()
    )
}

public struct LiveSystemSnapshot: Codable, Equatable {
    public var todayEvents: [CalendarEventItem] = []
    public var health: HealthSnapshot = .empty
    public var music: MusicSnapshot = .empty
    public var birthDate: Date = Calendar.current.date(from: DateComponents(year: 1998, month: 6, day: 15)) ?? Date()

    public static let fileName = "needgets16_live_system.json"

    public static func load() -> LiveSystemSnapshot {
        let url = NeedgetsStore.sharedContainerURL.appendingPathComponent(fileName)
        if let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(LiveSystemSnapshot.self, from: data) {
            return decoded
        }
        return LiveSystemSnapshot()
    }

    public func save() {
        let url = NeedgetsStore.sharedContainerURL.appendingPathComponent(Self.fileName)
        if let data = try? JSONEncoder().encode(self) {
            try? data.write(to: url, options: .atomic)
        }
    }
}
