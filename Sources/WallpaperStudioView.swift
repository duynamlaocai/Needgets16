import SwiftUI
import PhotosUI

struct WallpaperStudioView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var backgroundPhoto: UIImage? = nil
    @State private var saveAlertMessage: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Live Lock Screen / Dashboard Wallpaper Preview (9:19.5 aspect)
                    wallpaperCanvas(size: CGSize(width: 240, height: 520))
                        .frame(width: 240, height: 520)
                        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 34, style: .continuous)
                                .stroke(Color.primary.opacity(0.18), lineWidth: 3)
                        )
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)

                    Button {
                        exportWallpaperToPhotos()
                    } label: {
                        Label("Lưu hình nền vào Ảnh (HD)", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: 0xC83E2B))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal, 16)

                    // Studio Controls
                    VStack(spacing: 14) {
                        Picker("Bảng màu", selection: $store.wallpaperConfig.palette) {
                            ForEach(NeedgetsPalette.allCases) { p in
                                Text(p.displayName).tag(p)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label(backgroundPhoto == nil ? "Chọn ảnh nền của riêng bạn" : "Đổi ảnh nền khác", systemImage: "photo.fill")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if backgroundPhoto != nil {
                            HStack {
                                Text("Độ tối nền")
                                    .font(.caption)
                                Slider(value: $store.wallpaperConfig.dimOpacity, in: 0...0.8)
                                Button("Xóa ảnh", role: .destructive) {
                                    backgroundPhoto = nil
                                    store.wallpaperConfig.usePhotoBackground = false
                                }
                                .font(.caption)
                            }
                        }

                        Divider()

                        Toggle("Hiện Âm lịch & Can Chi", isOn: $store.wallpaperConfig.showLunarDate)
                        Toggle("Hiện Giờ Hoàng Đạo", isOn: $store.wallpaperConfig.showLuckyHours)
                        Toggle("Hiện Lịch Tháng", isOn: $store.wallpaperConfig.showMonthCalendar)
                        Toggle("Hiện Tiến độ năm", isOn: $store.wallpaperConfig.showYearProgress)
                        Toggle("Hiện Đếm ngược Tết", isOn: $store.wallpaperConfig.showCountdown)

                        TextField("Lời chúc / Ghi chú trên hình nền", text: $store.wallpaperConfig.blessingText)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 14)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Xưởng Hình Nền")
            .onChange(of: store.wallpaperConfig) { _ in
                store.save(reloadTimelines: false)
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run {
                            backgroundPhoto = img
                            store.wallpaperConfig.usePhotoBackground = true
                        }
                    }
                }
            }
            .alert("Xưởng Hình Nền", isPresented: Binding(
                get: { saveAlertMessage != nil },
                set: { if !$0 { saveAlertMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveAlertMessage ?? "")
            }
        }
    }

    @ViewBuilder
    private func wallpaperCanvas(size: CGSize) -> some View {
        let cfg = store.wallpaperConfig
        let date = Date()
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)
        let yp = LunarCalendarEngine.yearProgress(for: date)
        let nextTet = LunarCalendarEngine.nextTetDate(from: date)
        let daysToTet = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: date), to: Calendar.current.startOfDay(for: nextTet)).day ?? 0)
        let scale = size.width / 240.0

        ZStack {
            if let img = backgroundPhoto, cfg.usePhotoBackground {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .overlay(Color.black.opacity(cfg.dimOpacity))
            } else {
                cfg.palette.gradient
            }

            VStack(spacing: 12 * scale) {
                // Top safe area for iOS Lock Screen clock
                Spacer().frame(height: 115 * scale)

                if cfg.showLunarDate {
                    VStack(spacing: 3 * scale) {
                        Text("ÂM LỊCH \(lunar.shortString) · \(lunar.yearCanChi.uppercased())")
                            .font(.system(size: 10 * scale, weight: .bold, design: .rounded))
                            .foregroundColor(cfg.palette.accentColor)
                        Text("Ngày \(lunar.dayCanChi) · \(lunar.solarTerm)")
                            .font(.system(size: 11 * scale, weight: .medium))
                    }
                    .padding(.horizontal, 12 * scale)
                    .padding(.vertical, 8 * scale)
                    .background(cfg.palette.cardOverlay)
                    .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                }

                if cfg.showLuckyHours {
                    Text("Giờ tốt: \(lunar.luckyHoursCompact)")
                        .font(.system(size: 9.5 * scale, weight: .semibold))
                        .opacity(0.85)
                }

                if cfg.showMonthCalendar {
                    let calDesign = WidgetDesign(title: "Lịch", kind: .monthCalendar, palette: cfg.palette)
                    MonthCalendarWidgetCard(design: calDesign, date: date, sizeClass: .small)
                        .padding(10 * scale)
                        .frame(width: 196 * scale, height: 128 * scale)
                        .background(cfg.palette.cardOverlay)
                        .clipShape(RoundedRectangle(cornerRadius: 14 * scale))
                }

                HStack(spacing: 8 * scale) {
                    if cfg.showYearProgress {
                        VStack(alignment: .leading, spacing: 2 * scale) {
                            Text("TIẾN ĐỘ NĂM")
                                .font(.system(size: 7.5 * scale, weight: .bold))
                                .foregroundColor(cfg.palette.accentColor)
                            Text("\(Int(round(yp.fraction * 100)))%")
                                .font(.system(size: 18 * scale, weight: .bold, design: .rounded))
                            Text("Còn \(yp.daysLeft) ngày")
                                .font(.system(size: 8 * scale))
                                .opacity(0.75)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(9 * scale)
                        .background(cfg.palette.cardOverlay)
                        .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                    }

                    if cfg.showCountdown {
                        VStack(alignment: .leading, spacing: 2 * scale) {
                            Text("ĐẾM NGƯỢC TẾT")
                                .font(.system(size: 7.5 * scale, weight: .bold))
                                .foregroundColor(cfg.palette.accentColor)
                            Text("\(daysToTet) ngày")
                                .font(.system(size: 18 * scale, weight: .bold, design: .rounded))
                            Text("Tết Nguyên Đán")
                                .font(.system(size: 8 * scale))
                                .opacity(0.75)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(9 * scale)
                        .background(cfg.palette.cardOverlay)
                        .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                    }
                }
                .padding(.horizontal, 22 * scale)

                if !cfg.blessingText.isEmpty {
                    Text("“\(cfg.blessingText)”")
                        .font(.system(size: 10.5 * scale, weight: .medium, design: .serif))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 22 * scale)
                        .opacity(0.9)
                }

                Spacer()
            }
            .foregroundColor(cfg.usePhotoBackground && backgroundPhoto != nil ? .white : cfg.palette.primaryText)
        }
    }

    @MainActor
    private func exportWallpaperToPhotos() {
        let targetSize = CGSize(width: 1179, height: 2556) // iPhone 14/15/16 Pro native resolution
        let renderer = ImageRenderer(content: wallpaperCanvas(size: targetSize).frame(width: targetSize.width, height: targetSize.height))
        renderer.scale = 1.0
        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            saveAlertMessage = "Đã lưu hình nền HD (1179×2556) vào Thư viện Ảnh. Mở Ảnh › Chia sẻ › Dùng làm Hình nền."
        } else {
            saveAlertMessage = "Không thể xuất hình nền. Vui lòng thử lại."
        }
    }
}
