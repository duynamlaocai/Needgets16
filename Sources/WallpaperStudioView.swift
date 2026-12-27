import SwiftUI
import PhotosUI

enum WallpaperStudioMode: String, CaseIterable, Identifiable {
    case artPoster = "Hình nền nghệ thuật"
    case lichBloc = "Lịch Bloc Màn Hình Khóa"

    var id: String { rawValue }
}

struct WallpaperStudioView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var studioMode: WallpaperStudioMode = .artPoster
    @State private var selectedCategory: ArtCategory = .all
    @State private var selectedArt: ArtWallpaperItem = ArtWallpaperCatalog.all[0]
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var customPhoto: UIImage? = nil
    @State private var saveAlertMessage: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Mode Switcher: Art Wallpaper vs Lịch Bloc Màn Hình Khóa
                    Picker("Chế độ", selection: $studioMode) {
                        ForEach(WallpaperStudioMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)

                    // Live iPhone Lock Screen Preview (with mock 9:41 clock overlay in preview only)
                    ZStack(alignment: .top) {
                        wallpaperCanvas(size: CGSize(width: 248, height: 536), forExport: false)
                            .frame(width: 248, height: 536)

                        // Lock screen clock preview indicator (not baked into exported wallpaper)
                        VStack(spacing: 2) {
                            Text(previewDateHeader())
                                .font(.system(size: 11, weight: .semibold))
                            Text("9:41")
                                .font(.system(size: 50, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(previewClockColor)
                        .padding(.top, 38)
                        .allowsHitTesting(false)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .stroke(Color.primary.opacity(0.2), lineWidth: 3)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 16, y: 8)

                    // Save HD Wallpaper Button
                    Button {
                        exportWallpaperToPhotos()
                    } label: {
                        Label("Lưu hình nền HD vào Ảnh (1179×2556)", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: 0xC83E2B))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal, 16)

                    // Art Gallery Strip (y chang App Store screenshot: Tất cả, Việt Nam, Mơ màng, Trời anime, Tranh khắc)
                    if studioMode == .artPoster {
                        VStack(alignment: .leading, spacing: 10) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(ArtCategory.allCases) { cat in
                                        Button {
                                            selectedCategory = cat
                                        } label: {
                                            Text(cat.rawValue)
                                                .font(.caption.weight(.semibold))
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 7)
                                                .background(selectedCategory == cat ? Color(hex: 0xC83E2B) : Color(.secondarySystemGroupedBackground))
                                                .foregroundColor(selectedCategory == cat ? .white : .primary)
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(ArtWallpaperCatalog.items(for: selectedCategory)) { item in
                                        let isSelected = (customPhoto == nil && selectedArt.id == item.id)
                                        VStack(spacing: 5) {
                                            Group {
                                                if let ui = item.loadThumbnail() {
                                                    Image(uiImage: ui)
                                                        .resizable()
                                                        .scaledToFill()
                                                } else {
                                                    NeedgetsPalette.creamJar.gradient
                                                }
                                            }
                                            .frame(width: 78, height: 148)
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .stroke(isSelected ? Color(hex: 0xC83E2B) : Color.clear, lineWidth: 3)
                                            )

                                            Text(item.title)
                                                .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                                                .lineLimit(1)
                                                .frame(width: 80)
                                        }
                                        .onTapGesture {
                                            customPhoto = nil
                                            selectedArt = item
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }

                    // Customization Card
                    VStack(spacing: 12) {
                        if studioMode == .artPoster {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label(customPhoto == nil ? "Hoặc chọn ảnh từ Thư viện của bạn" : "Đổi ảnh từ Thư viện", systemImage: "photo.on.rectangle")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Toggle("Hiện ngày Âm lịch & Can Chi", isOn: $store.wallpaperConfig.showLunarDate)
                            Toggle("Hiện Giờ Hoàng Đạo", isOn: $store.wallpaperConfig.showLuckyHours)
                            Toggle("Hiện Đếm ngược Tết", isOn: $store.wallpaperConfig.showCountdown)
                        } else {
                            Picker("Màu nền khung Lịch Bloc", selection: $store.wallpaperConfig.palette) {
                                ForEach(NeedgetsPalette.allCases) { p in
                                    Text(p.displayName).tag(p)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        TextField("Câu danh ngôn / Lời chúc", text: $store.wallpaperConfig.blessingText)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Xưởng Hình Nền")
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run {
                            customPhoto = img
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

    private var previewClockColor: Color {
        if studioMode == .lichBloc {
            return store.wallpaperConfig.palette.primaryText
        }
        return (customPhoto == nil && selectedArt.isDarkText) ? Color(hex: 0x262626) : .white
    }

    private func previewDateHeader() -> String {
        let now = Date()
        let cal = Calendar.current
        return "\(LunarCalendarWidgetCard.viWeekday(now)), \(cal.component(.day, from: now)) tháng \(cal.component(.month, from: now))"
    }

    @ViewBuilder
    private func wallpaperCanvas(size: CGSize, forExport: Bool) -> some View {
        let scale = size.width / 248.0
        let date = Date()
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)

        if studioMode == .artPoster {
            let fg: Color = (customPhoto == nil && selectedArt.isDarkText) ? Color(hex: 0x23201D) : .white
            ZStack {
                if let img = customPhoto ?? selectedArt.loadImage() {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                } else {
                    store.wallpaperConfig.palette.gradient
                }

                VStack(spacing: 8 * scale) {
                    Spacer().frame(height: 122 * scale)

                    if store.wallpaperConfig.showLunarDate {
                        VStack(spacing: 2 * scale) {
                            Text("Âm lịch")
                                .font(.system(size: 10 * scale, weight: .semibold, design: .serif))
                                .opacity(0.75)
                            Text(lunar.shortString)
                                .font(.system(size: 26 * scale, weight: .bold, design: .serif))
                            Text(lunar.yearCanChi)
                                .font(.system(size: 11 * scale, weight: .medium, design: .serif))
                                .opacity(0.85)
                        }
                        .foregroundColor(fg)
                    }

                    if store.wallpaperConfig.showLuckyHours {
                        Text("Giờ tốt: \(lunar.luckyHoursCompact)")
                            .font(.system(size: 9.5 * scale, weight: .semibold))
                            .foregroundColor(fg.opacity(0.9))
                            .padding(.horizontal, 10 * scale)
                            .padding(.vertical, 4 * scale)
                            .background((selectedArt.isDarkText ? Color.white : Color.black).opacity(0.25))
                            .clipShape(Capsule())
                    }

                    if store.wallpaperConfig.showCountdown {
                        let nextTet = LunarCalendarEngine.nextTetDate(from: date)
                        let daysToTet = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: date), to: Calendar.current.startOfDay(for: nextTet)).day ?? 0)
                        Text("Còn \(daysToTet) ngày đến Tết Nguyên Đán")
                            .font(.system(size: 9.5 * scale, weight: .medium))
                            .foregroundColor(fg.opacity(0.85))
                    }

                    Spacer()

                    if !store.wallpaperConfig.blessingText.isEmpty {
                        Text(store.wallpaperConfig.blessingText)
                            .font(.system(size: 10 * scale, weight: .medium, design: .serif))
                            .foregroundColor(fg)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20 * scale)
                            .padding(.bottom, 34 * scale)
                    }
                }
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        } else {
            // Lịch Bloc Tờ Lịch y chang ảnh 2 trong App Store!
            let cal = Calendar.current
            let day = cal.component(.day, from: date)
            let month = cal.component(.month, from: date)
            let year = cal.component(.year, from: date)
            let luckyDetailed = LunarCalendarEngine.chiHours.filter { h in
                lunar.luckyHours.contains(where: { h.hasPrefix($0) })
            }

            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x6E1418), Color(hex: 0x3D080B)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(spacing: 10 * scale) {
                    Spacer().frame(height: 124 * scale)

                    // Tờ Lịch Bloc Đỏ - Trắng
                    VStack(spacing: 0) {
                        // Header Đỏ
                        Text("THÁNG \(month) NĂM \(year)")
                            .font(.system(size: 10 * scale, weight: .bold))
                            .tracking(1.0 * scale)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7 * scale)
                            .background(Color(hex: 0xB82424))

                        // Body Trắng Kem
                        VStack(spacing: 8 * scale) {
                            Text("\(day)")
                                .font(.system(size: 46 * scale, weight: .bold, design: .serif))
                                .foregroundColor(Color(hex: 0xB82424))

                            Text(LunarCalendarWidgetCard.viWeekday(date))
                                .font(.system(size: 13 * scale, weight: .bold, design: .serif))
                                .foregroundColor(Color(hex: 0x22201E))

                            Divider().padding(.horizontal, 10 * scale)

                            HStack(alignment: .top, spacing: 10 * scale) {
                                VStack(spacing: 2 * scale) {
                                    Text("NGÀY ÂM LỊCH")
                                        .font(.system(size: 7.5 * scale, weight: .bold))
                                        .foregroundColor(.gray)
                                    Text("\(lunar.day)")
                                        .font(.system(size: 26 * scale, weight: .bold, design: .serif))
                                        .foregroundColor(Color(hex: 0xB82424))
                                    Text("Tháng \(lunar.month)\(lunar.isLeapMonth ? " Nhuận" : "")")
                                        .font(.system(size: 9 * scale, weight: .semibold))
                                        .foregroundColor(Color(hex: 0x22201E))
                                }
                                .frame(maxWidth: .infinity)

                                Rectangle()
                                    .fill(Color.gray.opacity(0.25))
                                    .frame(width: 1 * scale, height: 54 * scale)

                                VStack(alignment: .leading, spacing: 3 * scale) {
                                    Text("Ngày \(lunar.dayCanChi)")
                                    Text("Tháng \(lunar.monthCanChi)")
                                    Text("Năm \(lunar.yearCanChi)")
                                    Text("Tiết \(lunar.solarTerm)")
                                }
                                .font(.system(size: 8.5 * scale, weight: .medium))
                                .foregroundColor(Color(hex: 0x33302D))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, 10 * scale)

                            Text(lunar.isHoangDaoDay ? "NGÀY HOÀNG ĐẠO · HÀNH \(lunar.dayElement.uppercased())" : "NGÀY HẮC ĐẠO · HÀNH \(lunar.dayElement.uppercased())")
                                .font(.system(size: 7.5 * scale, weight: .bold))
                                .foregroundColor(lunar.isHoangDaoDay ? Color(hex: 0xB82424) : Color(hex: 0x444444))
                                .padding(.horizontal, 8 * scale)
                                .padding(.vertical, 3 * scale)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4 * scale)
                                        .stroke(Color.gray.opacity(0.4), lineWidth: 0.8 * scale)
                                )

                            VStack(spacing: 3 * scale) {
                                Text("GIỜ HOÀNG ĐẠO")
                                    .font(.system(size: 7.5 * scale, weight: .bold))
                                    .foregroundColor(.gray)
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 2 * scale) {
                                    ForEach(luckyDetailed.prefix(6), id: \.self) { h in
                                        Text(h)
                                            .font(.system(size: 8 * scale, weight: .semibold))
                                            .foregroundColor(Color(hex: 0x2A2724))
                                    }
                                }
                            }
                            .padding(.horizontal, 10 * scale)

                            if !store.wallpaperConfig.blessingText.isEmpty {
                                Divider().padding(.horizontal, 10 * scale)
                                Text("“\(store.wallpaperConfig.blessingText)”")
                                    .font(.system(size: 8.5 * scale, weight: .medium, design: .serif))
                                    .italic()
                                    .foregroundColor(Color(hex: 0x3E3A36))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 10 * scale)
                            }
                        }
                        .padding(.vertical, 10 * scale)
                        .frame(maxWidth: .infinity)
                        .background(Color(hex: 0xFCF8F0))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16 * scale, style: .continuous))
                    .shadow(color: .black.opacity(0.35), radius: 10 * scale, y: 5 * scale)
                    .padding(.horizontal, 18 * scale)

                    Spacer()
                }
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
    }

    @MainActor
    private func exportWallpaperToPhotos() {
        let targetSize = CGSize(width: 1179, height: 2556)
        let renderer = ImageRenderer(content: wallpaperCanvas(size: targetSize, forExport: true).frame(width: targetSize.width, height: targetSize.height))
        renderer.scale = 1.0
        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            saveAlertMessage = "Đã lưu hình nền HD (1179×2556) vào Thư viện Ảnh. Mở Ảnh › Chia sẻ › Dùng làm Hình nền Màn hình khóa."
        } else {
            saveAlertMessage = "Không thể xuất hình nền. Vui lòng thử lại."
        }
    }
}
