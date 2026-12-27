import Foundation

public enum WidgetGroup: String, Codable, CaseIterable, Identifiable {
    case time       // Giờ & Lịch
    case countdowns // Đếm ngày
    case plan       // Việc cần làm
    case life       // Sức khỏe
    case outdoors   // Thời tiết
    case words      // Câu chữ
    case photos     // Ảnh
    case custom     // Tự thiết kế

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .time: return "Giờ & Lịch"
        case .countdowns: return "Đếm ngày"
        case .plan: return "Việc cần làm"
        case .life: return "Sức khỏe"
        case .outdoors: return "Thời tiết"
        case .words: return "Câu chữ"
        case .photos: return "Ảnh"
        case .custom: return "Tự thiết kế"
        }
    }

    public var sfSymbol: String {
        switch self {
        case .time: return "calendar.badge.clock"
        case .countdowns: return "hourglass"
        case .plan: return "checklist"
        case .life: return "heart.fill"
        case .outdoors: return "cloud.sun.fill"
        case .words: return "text.quote"
        case .photos: return "photo.on.rectangle.angled"
        case .custom: return "square.grid.2x2.fill"
        }
    }
}

public enum WidgetKind: String, Codable, CaseIterable, Identifiable {
    // Giờ & Lịch
    case lunarCalendar
    case monthCalendar
    case flipClock
    case analogClock
    case wordClock
    case worldClock
    case yearProgress

    // Đếm ngày
    case countdown
    case tetCountdown
    case daysSince
    case pregnancy
    case workday

    // Việc cần làm
    case todoList
    case habitTracker
    case focusTimer
    case kidsTimer
    case renewal

    // Sức khỏe
    case waterTally
    case medication
    case moodLog
    case healthSteps

    // Thời tiết
    case weatherAQI
    case daylight
    case moonPhase

    // Câu chữ
    case quoteCard
    case vocabCard
    case stickyNote
    case greeting

    // Ảnh & Âm nhạc
    case photoFrame
    case musicPlayer

    // Tự thiết kế
    case customCanvas

    public var id: String { rawValue }

    public var group: WidgetGroup {
        switch self {
        case .lunarCalendar, .monthCalendar, .flipClock, .analogClock, .wordClock, .worldClock, .yearProgress:
            return .time
        case .countdown, .tetCountdown, .daysSince, .pregnancy, .workday:
            return .countdowns
        case .todoList, .habitTracker, .focusTimer, .kidsTimer, .renewal:
            return .plan
        case .waterTally, .medication, .moodLog, .healthSteps:
            return .life
        case .weatherAQI, .daylight, .moonPhase:
            return .outdoors
        case .quoteCard, .vocabCard, .stickyNote, .greeting:
            return .words
        case .photoFrame, .musicPlayer:
            return .photos
        case .customCanvas:
            return .custom
        }
    }

    public var displayName: String {
        switch self {
        case .lunarCalendar: return "Lịch Âm Dương"
        case .monthCalendar: return "Lịch Tháng"
        case .flipClock: return "Đồng hồ lật"
        case .analogClock: return "Đồng hồ kim"
        case .wordClock: return "Đồng hồ chữ"
        case .worldClock: return "Giờ thế giới"
        case .yearProgress: return "Tiến độ năm"
        case .countdown: return "Đếm ngược"
        case .tetCountdown: return "Đếm ngược Tết"
        case .daysSince: return "Đếm ngày đã qua"
        case .pregnancy: return "Ngày dự sinh"
        case .workday: return "Giờ làm việc"
        case .todoList: return "Việc cần làm"
        case .habitTracker: return "Thói quen"
        case .focusTimer: return "Hẹn giờ tập trung"
        case .kidsTimer: return "Hẹn giờ cho bé"
        case .renewal: return "Gia hạn gói"
        case .waterTally: return "Đếm nước / Chạm"
        case .medication: return "Nhắc uống thuốc"
        case .moodLog: return "Tâm trạng"
        case .healthSteps: return "Bước chân & Sức khỏe"
        case .weatherAQI: return "Thời tiết & AQI"
        case .daylight: return "Mặt trời"
        case .moonPhase: return "Pha trăng"
        case .quoteCard: return "Câu nói hay"
        case .vocabCard: return "Thẻ từ vựng"
        case .stickyNote: return "Ghi chú nhanh"
        case .greeting: return "Lời chào"
        case .photoFrame: return "Khung ảnh"
        case .musicPlayer: return "Âm nhạc"
        case .customCanvas: return "Tự thiết kế"
        }
    }
}

public enum WidgetTapAction: String, Codable, CaseIterable, Identifiable {
    case openNeedgets
    case openURL
    case runShortcut
    case incrementCounter
    case decrementCounter

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .openNeedgets: return "Mở Needgets"
        case .openURL: return "Mở liên kết"
        case .runShortcut: return "Chạy Phím tắt"
        case .incrementCounter: return "Cộng thêm 1"
        case .decrementCounter: return "Trừ đi 1"
        }
    }
}

public struct NeedgetsTaskItem: Codable, Identifiable, Equatable {
    public var id: UUID = UUID()
    public var title: String
    public var isDone: Bool = false

    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

public struct MedicationDose: Codable, Identifiable, Equatable {
    public var id: UUID = UUID()
    public var name: String
    public var timeText: String
    public var takenToday: Bool = false

    public init(id: UUID = UUID(), name: String, timeText: String, takenToday: Bool = false) {
        self.id = id
        self.name = name
        self.timeText = timeText
        self.takenToday = takenToday
    }
}

public struct CustomCanvasElement: Codable, Identifiable, Equatable {
    public enum ElementKind: String, Codable, CaseIterable {
        case text
        case symbol
        case moon
        case counter
        case progress
        case shape
    }

    public var id: UUID = UUID()
    public var kind: ElementKind
    public var text: String // supports {lunar}, {date}, {time}, {weekday}, {yearProgress}, {daysToFullMoon}, {greeting}, {canChi}
    public var symbolName: String
    public var fontSize: Double
    public var x: Double // 0.0 ... 1.0
    public var y: Double // 0.0 ... 1.0
    public var isBold: Bool
    public var useAccentColor: Bool

    public init(
        id: UUID = UUID(),
        kind: ElementKind,
        text: String = "",
        symbolName: String = "sparkles",
        fontSize: Double = 18,
        x: Double = 0.5,
        y: Double = 0.5,
        isBold: Bool = true,
        useAccentColor: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.text = text
        self.symbolName = symbolName
        self.fontSize = fontSize
        self.x = x
        self.y = y
        self.isBold = isBold
        self.useAccentColor = useAccentColor
    }
}

public struct WidgetDesign: Codable, Identifiable, Equatable {
    public var id: UUID = UUID()
    public var title: String
    public var subtitle: String
    public var kind: WidgetKind
    public var palette: NeedgetsPalette
    public var fontStyle: NeedgetsFontStyle

    // Calendar & Time
    public var showLunar: Bool = true
    public var showLuckyHours: Bool = true
    public var worldClockCities: [String] = ["Asia/Ho_Chi_Minh", "Asia/Tokyo", "Europe/London", "America/New_York"]

    // Countdowns / Dates / Workday
    public var targetDate: Date = Date().addingTimeInterval(86400 * 30)
    public var startDate: Date = Date().addingTimeInterval(-86400 * 100)
    public var workdayStartHour: Int = 8
    public var workdayEndHour: Int = 17

    // Interactive Data
    public var tasks: [NeedgetsTaskItem] = []
    public var habitStreak: Int = 7
    public var habitCheckedDate: String = ""
    public var counterValue: Int = 4
    public var counterGoal: Int = 8
    public var counterLabel: String = "ly nước"
    public var counterResetDate: String = ""
    public var focusMinutes: Int = 25
    public var focusEndDate: Date? = nil
    public var medications: [MedicationDose] = []
    public var moodEmoji: String = "😊"
    public var moodLabel: String = "Bình yên"

    // Health
    public var stepGoal: Int = 8000
    public var userName: String = "Bạn"

    // Words & Notes
    public var noteText: String = "Hôm nay là một ngày tốt lành."
    public var vocabFront: String = "Serendipity"
    public var vocabBack: String = "Sự tình cờ may mắn"

    // Renewal
    public var renewalPrice: String = "79.000đ/tháng"

    // Photos
    public var photoFileName: String? = nil

    // Custom Canvas
    public var customElements: [CustomCanvasElement] = []

    // Tap Action
    public var tapAction: WidgetTapAction = .openNeedgets
    public var customURL: String = ""
    public var shortcutName: String = ""

    public init(
        id: UUID = UUID(),
        title: String,
        subtitle: String = "",
        kind: WidgetKind,
        palette: NeedgetsPalette = .creamJar,
        fontStyle: NeedgetsFontStyle = .rounded
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.kind = kind
        self.palette = palette
        self.fontStyle = fontStyle
    }
}

public struct WeatherSnapshot: Codable, Equatable {
    public var cityName: String
    public var temperatureC: Double
    public var feelsLikeC: Double
    public var highC: Double
    public var lowC: Double
    public var humidity: Int
    public var uvIndex: Int
    public var rainChance: Int
    public var weatherCode: Int
    public var usAQI: Int
    public var vnAQI: Int
    public var updatedAt: Date

    public var conditionVi: String {
        switch weatherCode {
        case 0: return "Trời quang"
        case 1, 2: return "Ít mây"
        case 3: return "Nhiều mây"
        case 45, 48: return "Sương mù"
        case 51...57: return "Mưa phùn"
        case 61...67: return "Mưa rào"
        case 80...82: return "Mưa rào rải rác"
        case 95...99: return "Dông bão"
        default: return "Mát mẻ"
        }
    }

    public var sfSymbol: String {
        switch weatherCode {
        case 0: return "sun.max.fill"
        case 1, 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51...67, 80...82: return "cloud.rain.fill"
        case 95...99: return "cloud.bolt.rain.fill"
        default: return "cloud.sun.fill"
        }
    }

    public var aqiStatusVi: String {
        switch vnAQI {
        case ..<51: return "Tốt"
        case 51...100: return "Trung bình"
        case 101...150: return "Kém"
        case 151...200: return "Xấu"
        case 201...300: return "Rất xấu"
        default: return "Nguy hại"
        }
    }

    public static let placeholder = WeatherSnapshot(
        cityName: "Hà Nội",
        temperatureC: 24,
        feelsLikeC: 25,
        highC: 27,
        lowC: 19,
        humidity: 68,
        uvIndex: 5,
        rainChance: 20,
        weatherCode: 2,
        usAQI: 42,
        vnAQI: 38,
        updatedAt: Date()
    )
}

public struct WallpaperConfig: Codable, Equatable {
    public var palette: NeedgetsPalette = .duskGlass
    public var showLunarDate: Bool = true
    public var showLuckyHours: Bool = true
    public var showMonthCalendar: Bool = true
    public var showYearProgress: Bool = true
    public var showTasks: Bool = true
    public var showCountdown: Bool = true
    public var countdownTitle: String = "Tết Nguyên Đán"
    public var blessingText: String = "Vạn sự hanh thông, bình an mỗi ngày"
    public var usePhotoBackground: Bool = false
    public var dimOpacity: Double = 0.35
}
