import Foundation
import SwiftUI
import UIKit
import WidgetKit

public final class NeedgetsStore: ObservableObject {
    public static let shared = NeedgetsStore()
    public static let appGroupID = "group.com.local.needgets16"

    @Published public var myWidgets: [WidgetDesign] = []
    @Published public var weather: WeatherSnapshot = .placeholder
    @Published public var wallpaperConfig: WallpaperConfig = WallpaperConfig()
    @Published public var useVNAQI: Bool = true
    @Published public var proUnlocked: Bool = true // 100% unlocked for TrollStore
    @Published public var selectedWidgetID: UUID? = nil

    private let fileName = "needgets16_state.json"
    private let weatherFileName = "needgets16_weather.json"

    private struct PersistedState: Codable {
        var myWidgets: [WidgetDesign]
        var wallpaperConfig: WallpaperConfig
        var useVNAQI: Bool
    }

    private init() {
        load()
    }

    public static var sharedContainerURL: URL {
        if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return url
        }
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    public static var photosDirectoryURL: URL {
        let dir = sharedContainerURL.appendingPathComponent("Photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    public func load() {
        let url = Self.sharedContainerURL.appendingPathComponent(fileName)
        if let data = try? Data(contentsOf: url),
           let state = try? JSONDecoder().decode(PersistedState.self, from: data),
           !state.myWidgets.isEmpty {
            self.myWidgets = state.myWidgets
            self.wallpaperConfig = state.wallpaperConfig
            self.useVNAQI = state.useVNAQI
        } else {
            self.myWidgets = Self.defaultStarterWidgets()
            save(reloadTimelines: false)
        }

        let wURL = Self.sharedContainerURL.appendingPathComponent(weatherFileName)
        if let wData = try? Data(contentsOf: wURL),
           let snap = try? JSONDecoder().decode(WeatherSnapshot.self, from: wData) {
            self.weather = snap
        }
    }

    public func save(reloadTimelines: Bool = true) {
        let state = PersistedState(myWidgets: myWidgets, wallpaperConfig: wallpaperConfig, useVNAQI: useVNAQI)
        let url = Self.sharedContainerURL.appendingPathComponent(fileName)
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: url, options: .atomic)
        }
        if reloadTimelines {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    public func addWidget(_ design: WidgetDesign) {
        var copy = design
        copy.id = UUID()
        myWidgets.insert(copy, at: 0)
        save()
    }

    public func updateWidget(_ design: WidgetDesign) {
        if let idx = myWidgets.firstIndex(where: { $0.id == design.id }) {
            myWidgets[idx] = design
            save()
        }
    }

    public func deleteWidget(id: UUID) {
        myWidgets.removeAll { $0.id == id }
        save()
    }

    public func widget(for id: UUID?) -> WidgetDesign {
        if let id, let found = myWidgets.first(where: { $0.id == id }) {
            return found
        }
        return myWidgets.first ?? Self.defaultStarterWidgets()[0]
    }

    public func incrementCounter(widgetID: UUID, delta: Int) {
        guard let idx = myWidgets.firstIndex(where: { $0.id == widgetID }) else { return }
        let today = Self.todayKey()
        if myWidgets[idx].counterResetDate != today {
            myWidgets[idx].counterValue = 0
            myWidgets[idx].counterResetDate = today
        }
        myWidgets[idx].counterValue = max(0, myWidgets[idx].counterValue + delta)
        save()
    }

    public func toggleHabit(widgetID: UUID) {
        guard let idx = myWidgets.firstIndex(where: { $0.id == widgetID }) else { return }
        let today = Self.todayKey()
        if myWidgets[idx].habitCheckedDate == today {
            myWidgets[idx].habitCheckedDate = ""
            myWidgets[idx].habitStreak = max(0, myWidgets[idx].habitStreak - 1)
        } else {
            myWidgets[idx].habitCheckedDate = today
            myWidgets[idx].habitStreak += 1
        }
        save()
    }

    public func toggleTask(widgetID: UUID, taskID: UUID) {
        guard let idx = myWidgets.firstIndex(where: { $0.id == widgetID }),
              let tIdx = myWidgets[idx].tasks.firstIndex(where: { $0.id == taskID }) else { return }
        myWidgets[idx].tasks[tIdx].isDone.toggle()
        save()
    }

    public func setMood(widgetID: UUID, emoji: String, label: String) {
        guard let idx = myWidgets.firstIndex(where: { $0.id == widgetID }) else { return }
        myWidgets[idx].moodEmoji = emoji
        myWidgets[idx].moodLabel = label
        save()
    }

    public func savePhoto(_ image: UIImage) -> String? {
        let name = "photo_\(UUID().uuidString).jpg"
        let url = Self.photosDirectoryURL.appendingPathComponent(name)
        guard let data = image.jpegData(compressionQuality: 0.85) else { return nil }
        do {
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    public func loadPhoto(named fileName: String?) -> UIImage? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let url = Self.photosDirectoryURL.appendingPathComponent(fileName)
        return UIImage(contentsOfFile: url.path)
    }

    public func handleDeepLink(_ url: URL, openExternal: ((URL) -> Void)? = nil) {
        guard url.scheme == "needgets16" || url.scheme == "needgets" else { return }
        let host = url.host ?? ""
        let parts = url.pathComponents.filter { $0 != "/" }
        switch host {
        case "widget":
            if let idStr = parts.first, let id = UUID(uuidString: idStr) {
                selectedWidgetID = id
            }
        case "counter":
            if parts.count >= 2, let id = UUID(uuidString: parts[1]) {
                incrementCounter(widgetID: id, delta: parts[0] == "dec" ? -1 : 1)
            }
        case "habit":
            if let idStr = parts.first, let id = UUID(uuidString: idStr) {
                toggleHabit(widgetID: id)
            }
        case "task":
            if parts.count >= 2, let wid = UUID(uuidString: parts[0]), let tid = UUID(uuidString: parts[1]) {
                toggleTask(widgetID: wid, taskID: tid)
            }
        case "open":
            if let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let raw = comps.queryItems?.first(where: { $0.name == "url" })?.value,
               let target = URL(string: raw) {
                openExternal?(target)
            }
        case "shortcut":
            if let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let name = comps.queryItems?.first(where: { $0.name == "name" })?.value,
               let encoded = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
               let scURL = URL(string: "shortcuts://run-shortcut?name=\(encoded)") {
                openExternal?(scURL)
            }
        default:
            break
        }
    }

    /// Fetches live weather & AQI from Open-Meteo (free, no API key required).
    public func refreshWeather(lat: Double = 21.0285, lon: Double = 105.8542, cityName: String = "Hà Nội") {
        let weatherURLStr = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code&daily=temperature_2m_max,temperature_2m_min,uv_index_max,precipitation_probability_max&timezone=auto&forecast_days=1"
        let aqiURLStr = "https://air-quality-api.open-meteo.com/v1/air-quality?latitude=\(lat)&longitude=\(lon)&current=us_aqi,pm2_5"

        guard let wURL = URL(string: weatherURLStr), let aURL = URL(string: aqiURLStr) else { return }

        Task {
            do {
                async let wReq = URLSession.shared.data(from: wURL)
                async let aReq = URLSession.shared.data(from: aURL)
                let ((wData, _), (aData, _)) = try await (wReq, aReq)

                if let wJson = try JSONSerialization.jsonObject(with: wData) as? [String: Any],
                   let current = wJson["current"] as? [String: Any],
                   let daily = wJson["daily"] as? [String: Any] {
                    let temp = current["temperature_2m"] as? Double ?? 24
                    let feels = current["apparent_temperature"] as? Double ?? temp
                    let hum = Int(current["relative_humidity_2m"] as? Double ?? 70)
                    let code = current["weather_code"] as? Int ?? 1
                    let high = (daily["temperature_2m_max"] as? [Double])?.first ?? (temp + 3)
                    let low = (daily["temperature_2m_min"] as? [Double])?.first ?? (temp - 4)
                    let uv = Int((daily["uv_index_max"] as? [Double])?.first ?? 5)
                    let rain = Int((daily["precipitation_probability_max"] as? [Double])?.first ?? 15)

                    var usAQI = 45
                    var pm25 = 12.0
                    if let aJson = try? JSONSerialization.jsonObject(with: aData) as? [String: Any],
                       let aCur = aJson["current"] as? [String: Any] {
                        usAQI = Int(aCur["us_aqi"] as? Double ?? 45)
                        pm25 = aCur["pm2_5"] as? Double ?? 12.0
                    }
                    let vnAQI = max(10, min(500, Int(pm25 * 3.1)))
                    let snap = WeatherSnapshot(
                        cityName: cityName,
                        temperatureC: temp,
                        feelsLikeC: feels,
                        highC: high,
                        lowC: low,
                        humidity: hum,
                        uvIndex: uv,
                        rainChance: rain,
                        weatherCode: code,
                        usAQI: usAQI,
                        vnAQI: vnAQI,
                        updatedAt: Date()
                    )
                    await MainActor.run {
                        self.weather = snap
                        let saveURL = Self.sharedContainerURL.appendingPathComponent(self.weatherFileName)
                        if let encoded = try? JSONEncoder().encode(snap) {
                            try? encoded.write(to: saveURL, options: .atomic)
                        }
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
            } catch {
                // Keep cached snapshot on network failure
            }
        }
    }

    public static func todayKey(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    public static func defaultStarterWidgets() -> [WidgetDesign] {
        var lunar = WidgetDesign(title: "Lịch Vạn Niên", subtitle: "Âm lịch & Giờ Hoàng Đạo", kind: .lunarCalendar, palette: .cinnabar, fontStyle: .serif)
        lunar.showLunar = true
        lunar.showLuckyHours = true

        var month = WidgetDesign(title: "Lịch Tháng", subtitle: "Dương & Âm lịch", kind: .monthCalendar, palette: .creamJar, fontStyle: .rounded)
        month.showLunar = true

        let tet = WidgetDesign(title: "Đếm ngược Tết", subtitle: "Tết Nguyên Đán", kind: .tetCountdown, palette: .envelopeRed, fontStyle: .serif)

        var todo = WidgetDesign(title: "Việc hôm nay", subtitle: "Danh sách ưu tiên", kind: .todoList, palette: .eggshell, fontStyle: .rounded)
        todo.tasks = [
            NeedgetsTaskItem(title: "Uống đủ 2L nước", isDone: true),
            NeedgetsTaskItem(title: "Hoàn thành báo cáo", isDone: false),
            NeedgetsTaskItem(title: "Đọc sách 20 phút", isDone: false)
        ]

        let weather = WidgetDesign(title: "Thời tiết & AQI", subtitle: "Chuẩn VN_AQI", kind: .weatherAQI, palette: .duskGlass, fontStyle: .rounded)

        return [lunar, month, tet, todo, weather]
    }

    public static func galleryPresets() -> [WidgetDesign] {
        var list: [WidgetDesign] = []

        // 1. Giờ & Lịch
        list.append(WidgetDesign(title: "Lịch Chu Sa", subtitle: "Âm lịch & Giờ Hoàng Đạo", kind: .lunarCalendar, palette: .cinnabar, fontStyle: .serif))
        list.append(WidgetDesign(title: "Âm Lịch Đất Nung", subtitle: "Can Chi & Tiết Khí", kind: .lunarCalendar, palette: .clay, fontStyle: .serif))
        list.append(WidgetDesign(title: "Lịch Tháng Vỏ Trứng", subtitle: "Dương & Âm từng ngày", kind: .monthCalendar, palette: .creamJar, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Đồng Hồ Lật Kính Đen", subtitle: "Flip Clock cổ điển", kind: .flipClock, palette: .blackGlass, fontStyle: .monospaced))
        list.append(WidgetDesign(title: "Đồng Hồ Ca Cao", subtitle: "Kim tối giản", kind: .analogClock, palette: .cocoa, fontStyle: .serif))
        list.append(WidgetDesign(title: "Đồng Hồ Chữ", subtitle: "Giờ bằng chữ Việt", kind: .wordClock, palette: .charcoalPrint, fontStyle: .script))
        list.append(WidgetDesign(title: "Giờ Thế Giới", subtitle: "Hà Nội · Tokyo · London", kind: .worldClock, palette: .cosmos, fontStyle: .monospaced))
        list.append(WidgetDesign(title: "Tiến Độ Năm", subtitle: "Năm qua những chấm", kind: .yearProgress, palette: .blackGlass, fontStyle: .rounded))

        // 2. Đếm ngày
        list.append(WidgetDesign(title: "Đếm Ngược Tết", subtitle: "Tết Nguyên Đán", kind: .tetCountdown, palette: .envelopeRed, fontStyle: .serif))
        var bday = WidgetDesign(title: "Đếm Ngược Màu Bơ", subtitle: "Sự kiện quan trọng", kind: .countdown, palette: .butter, fontStyle: .rounded)
        bday.targetDate = Date().addingTimeInterval(86400 * 45)
        list.append(bday)
        var love = WidgetDesign(title: "Đếm Ngày Đã Qua", subtitle: "Kỷ niệm đáng nhớ", kind: .daysSince, palette: .daoGlass, fontStyle: .script)
        love.startDate = Date().addingTimeInterval(-86400 * 365)
        list.append(love)
        var preg = WidgetDesign(title: "Đếm Ngày Gặp Con", subtitle: "Tuần thai & ngày dự sinh", kind: .pregnancy, palette: .blushGold, fontStyle: .rounded)
        preg.targetDate = Date().addingTimeInterval(86400 * 98)
        list.append(preg)
        list.append(WidgetDesign(title: "Giờ Làm Việc", subtitle: "8:00 – 17:30", kind: .workday, palette: .bluePen, fontStyle: .rounded))

        // 3. Việc cần làm
        var todo = WidgetDesign(title: "Việc Cần Làm", subtitle: "Chạm để hoàn thành", kind: .todoList, palette: .eggshell, fontStyle: .rounded)
        todo.tasks = [
            NeedgetsTaskItem(title: "Gọi về nhà", isDone: false),
            NeedgetsTaskItem(title: "Tập thể dục 30 phút", isDone: true),
            NeedgetsTaskItem(title: "Chuẩn bị việc ngày mai", isDone: false)
        ]
        list.append(todo)
        list.append(WidgetDesign(title: "Chuỗi Thói Quen", subtitle: "Duy trì mỗi ngày", kind: .habitTracker, palette: .sage, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Hẹn Giờ Tập Trung", subtitle: "Pomodoro 25 phút", kind: .focusTimer, palette: .charcoalPrint, fontStyle: .monospaced))
        var kids = WidgetDesign(title: "Hẹn Giờ Cho Bé", subtitle: "15 phút xem YouTube Kids", kind: .kidsTimer, palette: .butter, fontStyle: .rounded)
        kids.focusMinutes = 15
        list.append(kids)
        var ren = WidgetDesign(title: "Gia Hạn Gói", subtitle: "iCloud+ 200GB", kind: .renewal, palette: .duskGlass, fontStyle: .rounded)
        ren.targetDate = Date().addingTimeInterval(86400 * 12)
        list.append(ren)

        // 4. Sức khỏe
        list.append(WidgetDesign(title: "Đếm Nước Mỗi Ngày", subtitle: "Mục tiêu 8 ly", kind: .waterTally, palette: .bluePen, fontStyle: .rounded))
        var med = WidgetDesign(title: "Thuốc Sáng & Tối", subtitle: "Nhắc uống đúng giờ", kind: .medication, palette: .sage, fontStyle: .rounded)
        med.medications = [
            MedicationDose(name: "Vitamin D3", timeText: "08:00", takenToday: true),
            MedicationDose(name: "Omega-3", timeText: "20:00", takenToday: false)
        ]
        list.append(med)
        list.append(WidgetDesign(title: "Mây Tâm Trạng", subtitle: "Hôm nay bạn thế nào?", kind: .moodLog, palette: .daoGlass, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Bước Chân & Sức Khỏe", subtitle: "Mục tiêu 8.000 bước", kind: .healthSteps, palette: .blackGlass, fontStyle: .rounded))

        // 5. Thời tiết
        list.append(WidgetDesign(title: "Không Khí & Thời Tiết", subtitle: "Nhiệt độ · UV · VN_AQI", kind: .weatherAQI, palette: .duskGlass, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Mặt Trời Hôm Nay", subtitle: "Bình minh & Hoàng hôn", kind: .daylight, palette: .blushGold, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Trăng Vạn Niên", subtitle: "Pha trăng & Đếm đến Rằm", kind: .moonPhase, palette: .cosmos, fontStyle: .serif))

        // 6. Câu chữ
        var q = WidgetDesign(title: "Lời Hay Ý Đẹp", subtitle: "Mỗi ngày một câu", kind: .quoteCard, palette: .creamJar, fontStyle: .script)
        q.noteText = "Bình an không phải không có bão tố, mà là giữ tâm tĩnh lặng giữa cơn mưa."
        list.append(q)
        list.append(WidgetDesign(title: "Thẻ Từ Vựng", subtitle: "Học tiếng Anh mỗi ngày", kind: .vocabCard, palette: .eggshell, fontStyle: .serif))
        var note = WidgetDesign(title: "Ghi Chú Giấy Nhớ", subtitle: "Viết nhanh trên màn hình", kind: .stickyNote, palette: .butter, fontStyle: .rounded)
        note.noteText = "Đừng quên mua cà phê và mang áo khoác!"
        list.append(note)
        list.append(WidgetDesign(title: "Lời Chào Theo Giờ", subtitle: "Chào buổi sáng / chiều / tối", kind: .greeting, palette: .daoGlass, fontStyle: .script))

        // 7. Ảnh & Âm nhạc
        list.append(WidgetDesign(title: "Khung Ảnh Kỷ Niệm", subtitle: "Chọn ảnh từ Thư viện", kind: .photoFrame, palette: .blackGlass, fontStyle: .rounded))
        list.append(WidgetDesign(title: "Âm Nhạc Đang Phát", subtitle: "Apple Music & Điều khiển", kind: .musicPlayer, palette: .cocoa, fontStyle: .rounded))

        // 8. Tự thiết kế
        var custom = WidgetDesign(title: "Tự Thiết Kế", subtitle: "Kéo thả chữ, âm lịch, pha trăng", kind: .customCanvas, palette: .duskGlass, fontStyle: .rounded)
        custom.customElements = [
            CustomCanvasElement(kind: .text, text: "{greeting}", fontSize: 13, x: 0.5, y: 0.22, isBold: false, useAccentColor: true),
            CustomCanvasElement(kind: .text, text: "{time}", fontSize: 34, x: 0.5, y: 0.50, isBold: true, useAccentColor: false),
            CustomCanvasElement(kind: .text, text: "Âm lịch {lunar}", fontSize: 13, x: 0.5, y: 0.78, isBold: true, useAccentColor: false)
        ]
        list.append(custom)

        return list
    }
}
