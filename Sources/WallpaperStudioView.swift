import SwiftUI
import PhotosUI

enum WallpaperStudioMode: String, CaseIterable, Identifiable {
    case artPoster = "Nghệ thuật"
    case lichBloc = "Lịch Bloc"
    case lichBlocWoodcut = "Tranh khắc"
    case fengShui = "Phong thủy"
    case agenda = "Lịch trình"
    case bigMonth = "Tháng lớn"

    var id: String { rawValue }
}

struct WallpaperStudioView: View {
    @EnvironmentObject var store: NeedgetsStore
    @StateObject private var sys = SystemDataManager.shared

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
                    // 6 Dashboard Modes Horizontal Bar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(WallpaperStudioMode.allCases) { m in
                                Button {
                                    studioMode = m
                                    if m == .lichBlocWoodcut {
                                        selectedArt = ArtWallpaperCatalog.dailyWoodcut()
                                    }
                                } label: {
                                    Text(m.rawValue)
                                        .font(.caption.weight(.bold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(studioMode == m ? Color(hex: 0xC83E2B) : Color(.secondarySystemGroupedBackground))
                                        .foregroundColor(studioMode == m ? .white : .primary)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Live iPhone Lock Screen Preview
                    ZStack(alignment: .top) {
                        LockScreenWallpaperCanvasView(
                            mode: studioMode,
                            selectedArt: selectedArt,
                            customPhoto: customPhoto,
                            config: store.wallpaperConfig,
                            live: sys.snapshot,
                            tasks: store.myWidgets.first(where: { $0.kind == .todoList })?.tasks ?? [],
                            size: CGSize(width: 248, height: 536)
                        )
                        .frame(width: 248, height: 536)

                        VStack(spacing: 2) {
                            Text(previewDateHeader())
                                .font(.system(size: 11, weight: .semibold))
                            Text("9:41")
                                .font(.system(size: 50, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(previewClockColor)
                        .padding(.top, 36)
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

                    // 165 Art Wallpapers Browser
                    if studioMode == .artPoster || studioMode == .lichBlocWoodcut {
                        VStack(alignment: .leading, spacing: 10) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(ArtCategory.allCases) { cat in
                                        Button {
                                            selectedCategory = cat
                                        } label: {
                                            Text("\(cat.rawValue) (\(ArtWallpaperCatalog.items(for: cat).count))")
                                                .font(.caption.weight(.semibold))
                                                .padding(.horizontal, 12)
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

                    // Customization Controls
                    VStack(spacing: 12) {
                        if studioMode == .artPoster {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label(customPhoto == nil ? "Hoặc chọn ảnh từ Thư viện của bạn" : "Đổi ảnh từ Thư viện", systemImage: "photo.on.rectangle")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Toggle("Hiện ngày Âm lịch & Can Chi", isOn: $store.wallpaperConfig.showLunarDate)
                            Toggle("Hiện Giờ Hoàng Đạo", isOn: $store.wallpaperConfig.showLuckyHours)
                            Toggle("Hiện Đếm ngược Tết", isOn: $store.wallpaperConfig.showCountdown)
                        } else if studioMode == .fengShui {
                            DatePicker("Ngày sinh của bạn", selection: Binding(
                                get: { sys.snapshot.birthDate },
                                set: { sys.updateBirthDate($0) }
                            ), displayedComponents: .date)
                        } else if studioMode == .agenda || studioMode == .lichBloc {
                            if !sys.calendarAuthorized {
                                Button {
                                    sys.requestCalendarAccess()
                                } label: {
                                    Label("Cho phép đọc Apple Calendar để hiện sự kiện hôm nay", systemImage: "calendar.badge.plus")
                                        .font(.caption.bold())
                                }
                            } else {
                                HStack {
                                    Label("Đã đồng bộ \(sys.snapshot.todayEvents.count) sự kiện hôm nay", systemImage: "checkmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                    Spacer()
                                    Button("Làm mới") { sys.fetchTodayEvents() }
                                        .font(.caption.bold())
                                }
                            }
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
            .onChange(of: store.wallpaperConfig) { _ in
                store.save(reloadTimelines: false)
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run { customPhoto = img }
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
        switch studioMode {
        case .artPoster:
            return (customPhoto == nil && selectedArt.isDarkText) ? Color(hex: 0x262626) : .white
        case .lichBloc, .lichBlocWoodcut, .fengShui, .agenda, .bigMonth:
            return .white
        }
    }

    private func previewDateHeader() -> String {
        let now = Date()
        let cal = Calendar.current
        return "\(LunarCalendarWidgetCard.viWeekday(now)), \(cal.component(.day, from: now)) tháng \(cal.component(.month, from: now))"
    }

    @MainActor
    private func exportWallpaperToPhotos() {
        let targetSize = CGSize(width: 1179, height: 2556)
        let view = LockScreenWallpaperCanvasView(
            mode: studioMode,
            selectedArt: selectedArt,
            customPhoto: customPhoto,
            config: store.wallpaperConfig,
            live: sys.snapshot,
            tasks: store.myWidgets.first(where: { $0.kind == .todoList })?.tasks ?? [],
            size: targetSize
        )
        .frame(width: targetSize.width, height: targetSize.height)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        if let uiImage = renderer.uiImage {
            UIImageWriteToSavedPhotosAlbum(uiImage, nil, nil, nil)
            saveAlertMessage = "Đã lưu hình nền HD (1179×2556) vào Thư viện Ảnh. Mở Ảnh › Chia sẻ › Dùng làm Hình nền Màn hình khóa."
        } else {
            saveAlertMessage = "Không thể xuất hình nền. Vui lòng thử lại."
        }
    }
}

// MARK: - Shared Wallpaper Canvas (used by Studio Preview, HD Export & Shortcuts AppIntent)
struct LockScreenWallpaperCanvasView: View {
    let mode: WallpaperStudioMode
    let selectedArt: ArtWallpaperItem
    let customPhoto: UIImage?
    let config: WallpaperConfig
    let live: LiveSystemSnapshot
    let tasks: [NeedgetsTaskItem]
    let size: CGSize

    var body: some View {
        let scale = size.width / 248.0
        let date = Date()
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)

        switch mode {
        case .artPoster:
            artPosterBody(scale: scale, date: date, lunar: lunar)
        case .lichBloc:
            lichBlocBody(scale: scale, date: date, lunar: lunar, withWoodcut: false)
        case .lichBlocWoodcut:
            lichBlocBody(scale: scale, date: date, lunar: lunar, withWoodcut: true)
        case .fengShui:
            fengShuiBody(scale: scale, date: date, lunar: lunar)
        case .agenda:
            agendaBody(scale: scale, date: date, lunar: lunar)
        case .bigMonth:
            bigMonthBody(scale: scale, date: date, lunar: lunar)
        }
    }

    private func artPosterBody(scale: CGFloat, date: Date, lunar: LunarDateInfo) -> some View {
        let fg: Color = (customPhoto == nil && selectedArt.isDarkText) ? Color(hex: 0x23201D) : .white
        return ZStack {
            if let img = customPhoto ?? selectedArt.loadImage() {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
            } else {
                config.palette.gradient
            }

            VStack(spacing: 8 * scale) {
                Spacer().frame(height: 122 * scale)

                if config.showLunarDate {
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

                if config.showLuckyHours {
                    Text("Giờ tốt: \(lunar.luckyHoursCompact)")
                        .font(.system(size: 9.5 * scale, weight: .semibold))
                        .foregroundColor(fg.opacity(0.9))
                        .padding(.horizontal, 10 * scale)
                        .padding(.vertical, 4 * scale)
                        .background((selectedArt.isDarkText ? Color.white : Color.black).opacity(0.25))
                        .clipShape(Capsule())
                }

                if config.showCountdown {
                    let nextTet = LunarCalendarEngine.nextTetDate(from: date)
                    let daysToTet = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: date), to: Calendar.current.startOfDay(for: nextTet)).day ?? 0)
                    Text("Còn \(daysToTet) ngày đến Tết Nguyên Đán")
                        .font(.system(size: 9.5 * scale, weight: .medium))
                        .foregroundColor(fg.opacity(0.85))
                }

                Spacer()

                if !config.blessingText.isEmpty {
                    Text(config.blessingText)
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
    }

    private func lichBlocBody(scale: CGFloat, date: Date, lunar: LunarDateInfo, withWoodcut: Bool) -> some View {
        let cal = Calendar.current
        let day = cal.component(.day, from: date)
        let month = cal.component(.month, from: date)
        let year = cal.component(.year, from: date)
        let luckyDetailed = LunarCalendarEngine.chiHours.filter { h in
            lunar.luckyHours.contains(where: { h.hasPrefix($0) })
        }

        return ZStack {
            LinearGradient(
                colors: [Color(hex: 0x6E1418), Color(hex: 0x3D080B)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 8 * scale) {
                Spacer().frame(height: 118 * scale)

                VStack(spacing: 0) {
                    Text("THÁNG \(month) NĂM \(year)")
                        .font(.system(size: 9.5 * scale, weight: .bold))
                        .tracking(1.0 * scale)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6 * scale)
                        .background(Color(hex: 0xB82424))

                    if withWoodcut, let artImg = (selectedArt.category == .woodcut ? selectedArt : ArtWallpaperCatalog.dailyWoodcut(for: date)).loadImage() {
                        Image(uiImage: artImg)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 82 * scale)
                            .clipped()
                    }

                    VStack(spacing: 6 * scale) {
                        Text("\(day)")
                            .font(.system(size: withWoodcut ? 36 * scale : 44 * scale, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0xB82424))

                        Text(LunarCalendarWidgetCard.viWeekday(date))
                            .font(.system(size: 12 * scale, weight: .bold, design: .serif))
                            .foregroundColor(Color(hex: 0x22201E))

                        Divider().padding(.horizontal, 10 * scale)

                        HStack(alignment: .top, spacing: 8 * scale) {
                            VStack(spacing: 2 * scale) {
                                Text("NGÀY ÂM LỊCH")
                                    .font(.system(size: 7 * scale, weight: .bold))
                                    .foregroundColor(.gray)
                                Text("\(lunar.day)")
                                    .font(.system(size: 24 * scale, weight: .bold, design: .serif))
                                    .foregroundColor(Color(hex: 0xB82424))
                                Text("Tháng \(lunar.month)\(lunar.isLeapMonth ? "N" : "")")
                                    .font(.system(size: 8.5 * scale, weight: .semibold))
                                    .foregroundColor(Color(hex: 0x22201E))
                            }
                            .frame(maxWidth: .infinity)

                            Rectangle()
                                .fill(Color.gray.opacity(0.25))
                                .frame(width: 1 * scale, height: 48 * scale)

                            VStack(alignment: .leading, spacing: 2.5 * scale) {
                                Text("Ngày \(lunar.dayCanChi)")
                                Text("Tháng \(lunar.monthCanChi)")
                                Text("Năm \(lunar.yearCanChi)")
                                Text("Tiết \(lunar.solarTerm)")
                            }
                            .font(.system(size: 8 * scale, weight: .medium))
                            .foregroundColor(Color(hex: 0x33302D))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 10 * scale)

                        Text(lunar.isHoangDaoDay ? "NGÀY HOÀNG ĐẠO · HÀNH \(lunar.dayElement.uppercased())" : "NGÀY HẮC ĐẠO · HÀNH \(lunar.dayElement.uppercased())")
                            .font(.system(size: 7 * scale, weight: .bold))
                            .foregroundColor(lunar.isHoangDaoDay ? Color(hex: 0xB82424) : Color(hex: 0x444444))
                            .padding(.horizontal, 7 * scale)
                            .padding(.vertical, 2.5 * scale)
                            .overlay(
                                RoundedRectangle(cornerRadius: 4 * scale)
                                    .stroke(Color.gray.opacity(0.4), lineWidth: 0.8 * scale)
                            )

                        VStack(spacing: 2 * scale) {
                            Text("GIỜ HOÀNG ĐẠO")
                                .font(.system(size: 7 * scale, weight: .bold))
                                .foregroundColor(.gray)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 2 * scale) {
                                ForEach(luckyDetailed.prefix(6), id: \.self) { h in
                                    Text(h)
                                        .font(.system(size: 7.5 * scale, weight: .semibold))
                                        .foregroundColor(Color(hex: 0x2A2724))
                                }
                            }
                        }
                        .padding(.horizontal, 10 * scale)

                        if !config.blessingText.isEmpty {
                            Divider().padding(.horizontal, 10 * scale)
                            Text("“\(config.blessingText)”")
                                .font(.system(size: 8 * scale, weight: .medium, design: .serif))
                                .italic()
                                .foregroundColor(Color(hex: 0x3E3A36))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 10 * scale)
                        }
                    }
                    .padding(.vertical, 8 * scale)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: 0xFCF8F0))
                }
                .clipShape(RoundedRectangle(cornerRadius: 16 * scale, style: .continuous))
                .shadow(color: .black.opacity(0.35), radius: 10 * scale, y: 5 * scale)
                .padding(.horizontal, 18 * scale)

                // Real Apple Calendar events pill under the bloc card
                if let first = live.todayEvents.first {
                    HStack(spacing: 5 * scale) {
                        Image(systemName: "calendar")
                            .font(.system(size: 8 * scale))
                        Text("\(live.todayEvents.count) sự kiện hôm nay · \(first.timeText) \(first.title)")
                            .font(.system(size: 8 * scale, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundColor(Color(hex: 0xFFD57E))
                    .padding(.horizontal, 10 * scale)
                    .padding(.vertical, 5 * scale)
                    .background(Color.black.opacity(0.32))
                    .clipShape(Capsule())
                    .padding(.horizontal, 18 * scale)
                }

                Spacer()
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func fengShuiBody(scale: CGFloat, date: Date, lunar: LunarDateInfo) -> some View {
        let fs = FengShuiEngine.analyze(birthDate: live.birthDate, on: date)
        return ZStack {
            NeedgetsPalette.cosmos.gradient
            VStack(spacing: 10 * scale) {
                Spacer().frame(height: 124 * scale)

                VStack(spacing: 4 * scale) {
                    Text("\(fs.userZodiacEmoji) MỆNH \(fs.userElement.uppercased()) · TUỔI \(fs.userZodiac.uppercased())")
                        .font(.system(size: 9.5 * scale, weight: .bold))
                        .foregroundColor(Color(hex: 0xFFD57E))
                    Text("Hôm nay: \(fs.compatibilityLabel)")
                        .font(.system(size: 16 * scale, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                    Text("Âm lịch \(lunar.shortString) · Ngày \(lunar.dayCanChi) (Hành \(lunar.dayElement))")
                        .font(.system(size: 8.5 * scale))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(12 * scale)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14 * scale))
                .padding(.horizontal, 18 * scale)

                HStack(spacing: 8 * scale) {
                    VStack(alignment: .leading, spacing: 3 * scale) {
                        Text("THẦN SỐ HỌC")
                            .font(.system(size: 7.5 * scale, weight: .bold))
                            .foregroundColor(Color(hex: 0x7DD3FC))
                        Text("Số \(fs.lifePathNumber)")
                            .font(.system(size: 18 * scale, weight: .bold, design: .rounded))
                        Text(fs.numerologyTitle)
                            .font(.system(size: 8 * scale))
                            .opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10 * scale)
                    .background(Color.white.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12 * scale))

                    VStack(alignment: .leading, spacing: 3 * scale) {
                        Text("HOÀNG ĐẠO")
                            .font(.system(size: 7.5 * scale, weight: .bold))
                            .foregroundColor(Color(hex: 0x7DD3FC))
                        Text(fs.starSignVi)
                            .font(.system(size: 13 * scale, weight: .bold))
                        Text("Màu tốt: \(fs.luckyColors.prefix(2).joined(separator: ", "))")
                            .font(.system(size: 8 * scale))
                            .opacity(0.85)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10 * scale)
                    .background(Color.white.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 18 * scale)

                VStack(spacing: 4 * scale) {
                    Text("SỐ THIÊN THẦN HÔM NAY")
                        .font(.system(size: 7.5 * scale, weight: .bold))
                        .foregroundColor(Color(hex: 0xFFD57E))
                    Text(fs.angelNumber)
                        .font(.system(size: 12 * scale, weight: .bold))
                        .foregroundColor(.white)
                    Text("Giờ hoàng đạo: \(lunar.luckyHoursCompact)")
                        .font(.system(size: 8.5 * scale))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(10 * scale)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                .padding(.horizontal, 18 * scale)

                Spacer()
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func agendaBody(scale: CGFloat, date: Date, lunar: LunarDateInfo) -> some View {
        ZStack {
            NeedgetsPalette.duskGlass.gradient
            VStack(alignment: .leading, spacing: 10 * scale) {
                Spacer().frame(height: 122 * scale)

                VStack(alignment: .leading, spacing: 5 * scale) {
                    Text("SỰ KIỆN HÔM NAY · ÂL \(lunar.shortString)")
                        .font(.system(size: 8.5 * scale, weight: .bold))
                        .foregroundColor(Color(hex: 0x8BA8FF))
                    if live.todayEvents.isEmpty {
                        Text("Không có sự kiện nào trong Apple Calendar hôm nay")
                            .font(.system(size: 9.5 * scale))
                            .opacity(0.75)
                    } else {
                        ForEach(live.todayEvents.prefix(4)) { ev in
                            HStack(spacing: 6 * scale) {
                                Text(ev.timeText)
                                    .font(.system(size: 8.5 * scale, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: 0x8BA8FF))
                                Text(ev.title)
                                    .font(.system(size: 9.5 * scale, weight: .medium))
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .padding(12 * scale)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14 * scale))

                VStack(alignment: .leading, spacing: 5 * scale) {
                    Text("VIỆC CẦN LÀM (EISENHOWER)")
                        .font(.system(size: 8.5 * scale, weight: .bold))
                        .foregroundColor(Color(hex: 0xFFD57E))
                    if tasks.isEmpty {
                        Text("Thêm việc trong tab Tiện ích để hiện tại đây")
                            .font(.system(size: 9.5 * scale))
                            .opacity(0.75)
                    } else {
                        ForEach(tasks.prefix(5)) { t in
                            HStack(spacing: 6 * scale) {
                                Image(systemName: t.isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 9 * scale))
                                Text(t.title)
                                    .font(.system(size: 9.5 * scale))
                                    .strikethrough(t.isDone)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .padding(12 * scale)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 14 * scale))

                Spacer()
            }
            .foregroundColor(.white)
            .padding(.horizontal, 18 * scale)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func bigMonthBody(scale: CGFloat, date: Date, lunar: LunarDateInfo) -> some View {
        let yp = LunarCalendarEngine.yearProgress(for: date)
        let nextTet = LunarCalendarEngine.nextTetDate(from: date)
        let daysToTet = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: date), to: Calendar.current.startOfDay(for: nextTet)).day ?? 0)
        let calDesign = WidgetDesign(title: "Lịch", kind: .monthCalendar, palette: .blackGlass)

        return ZStack {
            NeedgetsPalette.blackGlass.gradient
            VStack(spacing: 12 * scale) {
                Spacer().frame(height: 122 * scale)

                MonthCalendarWidgetCard(design: calDesign, date: date, sizeClass: .large)
                    .padding(12 * scale)
                    .frame(width: 212 * scale, height: 196 * scale)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16 * scale))

                HStack(spacing: 8 * scale) {
                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text("TIẾN ĐỘ NĂM")
                            .font(.system(size: 7.5 * scale, weight: .bold))
                            .foregroundColor(Color(hex: 0xFF7A59))
                        Text("\(Int(round(yp.fraction * 100)))%")
                            .font(.system(size: 18 * scale, weight: .bold, design: .rounded))
                        Text("Còn \(yp.daysLeft) ngày")
                            .font(.system(size: 8 * scale))
                            .opacity(0.75)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10 * scale)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12 * scale))

                    VStack(alignment: .leading, spacing: 2 * scale) {
                        Text("ĐẾM NGƯỢC TẾT")
                            .font(.system(size: 7.5 * scale, weight: .bold))
                            .foregroundColor(Color(hex: 0xFF7A59))
                        Text("\(daysToTet) ngày")
                            .font(.system(size: 18 * scale, weight: .bold, design: .rounded))
                        Text("ÂL \(lunar.shortString)")
                            .font(.system(size: 8 * scale))
                            .opacity(0.75)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10 * scale)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12 * scale))
                }
                .padding(.horizontal, 18 * scale)

                Spacer()
            }
            .foregroundColor(.white)
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }
}
