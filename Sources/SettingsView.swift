import SwiftUI
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject var store: NeedgetsStore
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
                            Text("Needgets16 Pro · TrollStore Edition")
                                .font(.headline)
                            Text("Đã mở khóa 100% tiện ích, Xưởng hình nền & Tự thiết kế cho iOS 16+")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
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
                        Label("Làm mới toàn bộ tiện ích trên Màn hình chính", systemImage: "arrow.clockwise")
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Cách thêm tiện ích trên iOS 16:")
                            .font(.caption.bold())
                        Text("1. Nhấn giữ Màn hình chính hoặc Màn hình khóa › chạm dấu +.\n2. Tìm “Needgets” và chọn cỡ Nhỏ, Vừa, Lớn hoặc Tiện ích Màn hình khóa.\n3. Sắp xếp thứ tự tiện ích trong tab “Tiện ích” (Vị trí #1, #2, #3...).")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Thông tin bản dựng") {
                    LabeledContent("Phiên bản", value: "1.9.3 (iOS 16 Clone)")
                    LabeledContent("Bundle ID", value: "com.local.needgets16")
                    LabeledContent("App Group", value: NeedgetsStore.appGroupID)
                    LabeledContent("Hỗ trợ", value: "iOS 16.0+ · TrollStore")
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
