import SwiftUI
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject var store: NeedgetsStore
    @StateObject private var sys = SystemDataManager.shared
    @State private var selectedCity = "Hà Nội"
    @State private var reloadedNotice = false

    private let vietnamCities: [(name: String, lat: Double, lon: Double)] = [
        ("Hà Nội", 21.0285, 105.8542),
        ("TP. Hồ Chí Minh", 10.8231, 106.6297),
        ("Đà Nẵng", 16.0544, 108.2022),
        ("Hải Phòng", 20.8449, 106.6881),
        ("Cần Thơ", 10.0452, 105.7469),
        ("Nha Trang", 12.2388, 109.1967),
        ("Đà Lạt", 11.9404, 108.4583),
        ("Huế", 16.4637, 107.5909)
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "crown.fill")
                            .font(.title2)
                            .foregroundColor(.yellow)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Needgets16 Pro · Full TrollStore")
                                .font(.headline)
                            Text("165 ảnh nghệ thuật, Lịch Bloc Tranh Khắc, Tự đổi mỗi sáng, EventKit & HealthKit")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Hồ sơ Phong thủy & Thần số học") {
                    DatePicker("Ngày sinh", selection: Binding(
                        get: { sys.snapshot.birthDate },
                        set: { sys.updateBirthDate($0) }
                    ), displayedComponents: .date)
                    let fs = FengShuiEngine.analyze(birthDate: sys.snapshot.birthDate)
                    LabeledContent("Bản mệnh", value: "\(fs.userZodiacEmoji) Mệnh \(fs.userElement) · Tuổi \(fs.userZodiac)")
                    LabeledContent("Thần số học", value: "Số \(fs.lifePathNumber) · \(fs.numerologyTitle)")
                    LabeledContent("Cung Hoàng Đạo", value: fs.starSignVi)
                }

                Section("Kết nối dữ liệu thật trên iPhone") {
                    Button {
                        sys.requestCalendarAccess()
                    } label: {
                        HStack {
                            Label("Apple Calendar (Lịch)", systemImage: "calendar")
                            Spacer()
                            Text(sys.calendarAuthorized ? "Đã bật (\(sys.snapshot.todayEvents.count) sự kiện)" : "Bật ngay")
                                .font(.caption)
                                .foregroundColor(sys.calendarAuthorized ? .green : .accentColor)
                        }
                    }

                    Button {
                        sys.requestHealthAccess()
                    } label: {
                        HStack {
                            Label("Sức khỏe (HealthKit)", systemImage: "heart.fill")
                            Spacer()
                            Text(sys.snapshot.health.isAuthorized ? "\(sys.snapshot.health.steps) bước" : "Bật ngay")
                                .font(.caption)
                                .foregroundColor(sys.snapshot.health.isAuthorized ? .green : .accentColor)
                        }
                    }

                    Button {
                        sys.refreshNowPlaying()
                    } label: {
                        HStack {
                            Label("Apple Music", systemImage: "music.note")
                            Spacer()
                            Text(sys.snapshot.music.title)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                }

                Section("Tự đổi hình nền Lịch Bloc mỗi sáng (Phím tắt)") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Thiết lập 1 lần trong app Phím tắt (Shortcuts) trên iOS 16:")
                            .font(.caption.bold())
                        Text("1. Mở Phím tắt › Tự động hóa › Tạo mục tự động hóa cá nhân › Thời gian trong ngày (06:00 hằng ngày).\n2. Thêm tác vụ: tìm “Needgets” › chọn “Lấy hình nền Lịch Bloc hôm nay”.\n3. Thêm tác vụ tiếp theo: “Chuyển đổi giữa các hình nền” hoặc “Đặt ảnh hình nền” (chọn Màn hình khóa, tắt Hỏi trước khi chạy).")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Thời tiết & Chất lượng không khí") {
                    Picker("Thành phố", selection: $selectedCity) {
                        ForEach(vietnamCities, id: \.name) { c in
                            Text(c.name).tag(c.name)
                        }
                    }
                    .onChange(of: selectedCity) { city in
                        if let found = vietnamCities.first(where: { $0.name == city }) {
                            store.refreshWeather(lat: found.lat, lon: found.lon, cityName: found.name)
                        }
                    }

                    Toggle("Dùng chuẩn VN_AQI (Việt Nam)", isOn: $store.useVNAQI)
                        .onChange(of: store.useVNAQI) { _ in store.save() }

                    Button("Cập nhật thời tiết ngay") {
                        if let found = vietnamCities.first(where: { $0.name == selectedCity }) {
                            store.refreshWeather(lat: found.lat, lon: found.lon, cityName: found.name)
                        }
                    }
                }

                Section("Tiện ích iOS 16 (WidgetKit)") {
                    Button {
                        WidgetCenter.shared.reloadAllTimelines()
                        reloadedNotice = true
                    } label: {
                        Label("Làm mới toàn bộ tiện ích Màn hình chính & khóa", systemImage: "arrow.clockwise")
                    }
                    LabeledContent("Phiên bản", value: "1.9.3-b5 (Full iOS 16)")
                    LabeledContent("App Group", value: NeedgetsStore.appGroupID)
                }
            }
            .navigationTitle("Cài đặt")
            .alert("Đã làm mới", isPresented: $reloadedNotice) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Toàn bộ tiện ích Needgets trên Màn hình chính và Màn hình khóa đã được yêu cầu cập nhật.")
            }
        }
    }
}
