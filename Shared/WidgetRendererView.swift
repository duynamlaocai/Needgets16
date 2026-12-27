import SwiftUI

public enum WidgetPreviewSize: String, CaseIterable, Identifiable {
    case small = "Nhỏ"
    case medium = "Vừa"
    case large = "Lớn"

    public var id: String { rawValue }

    public var frameSize: CGSize {
        switch self {
        case .small: return CGSize(width: 162, height: 162)
        case .medium: return CGSize(width: 338, height: 162)
        case .large: return CGSize(width: 338, height: 350)
        }
    }
}

public struct WidgetRendererView: View {
    public let design: WidgetDesign
    public let date: Date
    public let weather: WeatherSnapshot
    public let useVNAQI: Bool
    public let sizeClass: WidgetPreviewSize
    public var photoImage: UIImage? = nil

    public init(
        design: WidgetDesign,
        date: Date = Date(),
        weather: WeatherSnapshot = .placeholder,
        useVNAQI: Bool = true,
        sizeClass: WidgetPreviewSize = .small,
        photoImage: UIImage? = nil
    ) {
        self.design = design
        self.date = date
        self.weather = weather
        self.useVNAQI = useVNAQI
        self.sizeClass = sizeClass
        self.photoImage = photoImage
    }

    public var body: some View {
        ZStack {
            if design.kind == .photoFrame, let img = photoImage ?? NeedgetsStore.shared.loadPhoto(named: design.photoFileName) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .overlay(
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.45)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    )
            } else {
                design.palette.gradient
            }

            contentView
                .padding(sizeClass == .small ? 12 : 15)
        }
        .foregroundColor(design.palette.primaryText)
        .clipped()
    }

    @ViewBuilder
    private var contentView: some View {
        switch design.kind {
        case .lunarCalendar:
            LunarCalendarWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .monthCalendar:
            MonthCalendarWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .flipClock:
            FlipClockWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .analogClock:
            AnalogClockWidgetCard(design: design, date: date)
        case .wordClock:
            WordClockWidgetCard(design: design, date: date)
        case .worldClock:
            WorldClockWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .yearProgress:
            YearProgressWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .countdown, .tetCountdown, .daysSince, .pregnancy, .renewal:
            CountdownWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .workday:
            WorkdayWidgetCard(design: design, date: date)
        case .todoList:
            TodoWidgetCard(design: design, sizeClass: sizeClass)
        case .habitTracker:
            HabitWidgetCard(design: design)
        case .focusTimer, .kidsTimer:
            FocusTimerWidgetCard(design: design, date: date)
        case .waterTally:
            WaterTallyWidgetCard(design: design)
        case .medication:
            MedicationWidgetCard(design: design)
        case .moodLog:
            MoodWidgetCard(design: design)
        case .healthSteps:
            HealthStepsWidgetCard(design: design)
        case .weatherAQI:
            WeatherAQIWidgetCard(design: design, weather: weather, useVNAQI: useVNAQI, sizeClass: sizeClass)
        case .daylight:
            DaylightWidgetCard(design: design, date: date)
        case .moonPhase:
            MoonPhaseWidgetCard(design: design, date: date, sizeClass: sizeClass)
        case .quoteCard, .stickyNote:
            QuoteNoteWidgetCard(design: design)
        case .vocabCard:
            VocabWidgetCard(design: design)
        case .greeting:
            GreetingWidgetCard(design: design, date: date)
        case .photoFrame:
            PhotoFrameWidgetCard(design: design, date: date)
        case .musicPlayer:
            MusicWidgetCard(design: design)
        case .customCanvas:
            CustomCanvasWidgetCard(design: design, date: date)
        }
    }
}

// MARK: - Lock Screen Accessory Renderer (iOS 16+)
public struct LockScreenWidgetView: View {
    public let design: WidgetDesign
    public let date: Date
    public let isCircular: Bool
    public let isInline: Bool

    public init(design: WidgetDesign, date: Date = Date(), isCircular: Bool = false, isInline: Bool = false) {
        self.design = design
        self.date = date
        self.isCircular = isCircular
        self.isInline = isInline
    }

    public var body: some View {
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)
        let moon = LunarCalendarEngine.moonPhase(for: date)
        if isInline {
            Text("ÂL \(lunar.shortString) · \(lunar.dayCanChi)")
        } else if isCircular {
            VStack(spacing: 1) {
                Text("ÂL")
                    .font(.system(size: 9, weight: .bold))
                    .opacity(0.75)
                Text("\(lunar.day)")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                Text("T\(lunar.month)")
                    .font(.system(size: 9, weight: .semibold))
                    .opacity(0.8)
            }
        } else {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: moon.sfSymbol)
                        .font(.system(size: 11))
                    Text("Âm lịch \(lunar.shortString)")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                    Spacer(minLength: 0)
                    Text(lunar.isHoangDaoDay ? "Hoàng đạo" : "Hắc đạo")
                        .font(.system(size: 10, weight: .semibold))
                        .opacity(0.8)
                }
                Text("Ngày \(lunar.dayCanChi) · \(lunar.solarTerm)")
                    .font(.system(size: 11))
                    .lineLimit(1)
                Text("Giờ tốt: \(lunar.luckyHours.prefix(4).joined(separator: ", "))")
                    .font(.system(size: 10))
                    .opacity(0.8)
                    .lineLimit(1)
            }
        }
    }
}
