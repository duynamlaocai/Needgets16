import SwiftUI
import PhotosUI

struct MyWidgetsView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var editingDesign: WidgetDesign? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.myWidgets.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "rectangle.stack.badge.plus")
                            .font(.system(size: 46))
                            .foregroundColor(.secondary)
                        Text("Tiện ích của bạn sẽ ở đây")
                            .font(.headline)
                        Text("Chọn mẫu từ tab Khám phá hoặc nhấn + để tự thiết kế.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(Array(store.myWidgets.enumerated()), id: \.element.id) { idx, design in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("#\(idx + 1) · \(design.title)")
                                        .font(.headline)
                                    Spacer()
                                    Button("Sửa") {
                                        editingDesign = design
                                    }
                                    .font(.subheadline.bold())
                                    Button(role: .destructive) {
                                        store.deleteWidget(id: design.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.subheadline)
                                    }
                                }

                                WidgetRendererView(
                                    design: design,
                                    date: Date(),
                                    weather: store.weather,
                                    useVNAQI: store.useVNAQI,
                                    sizeClass: .medium
                                )
                                .frame(height: 162)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .onTapGesture {
                                    editingDesign = design
                                }

                                // Quick interactive controls right inside My Widgets
                                quickActionsRow(for: design)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        }
                    }
                    .padding(16)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Tiện ích của tôi")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        var custom = WidgetDesign(title: "Tiện ích tự tạo", kind: .customCanvas, palette: .duskGlass)
                        custom.customElements = [
                            CustomCanvasElement(kind: .text, text: "{weekday}", fontSize: 13, x: 0.5, y: 0.22, isBold: true, useAccentColor: true),
                            CustomCanvasElement(kind: .text, text: "{time}", fontSize: 34, x: 0.5, y: 0.5, isBold: true, useAccentColor: false),
                            CustomCanvasElement(kind: .text, text: "ÂL {lunar} · {canChi}", fontSize: 12, x: 0.5, y: 0.78, isBold: false, useAccentColor: false)
                        ]
                        editingDesign = custom
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(item: $editingDesign) { d in
                let isNew = !store.myWidgets.contains(where: { $0.id == d.id })
                WidgetEditorView(design: d, isNew: isNew) { saved in
                    if isNew {
                        store.addWidget(saved)
                    } else {
                        store.updateWidget(saved)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func quickActionsRow(for design: WidgetDesign) -> some View {
        switch design.kind {
        case .waterTally:
            HStack {
                Button("-1") { store.incrementCounter(widgetID: design.id, delta: -1) }
                    .buttonStyle(.bordered)
                Button("+1 \(design.counterLabel)") { store.incrementCounter(widgetID: design.id, delta: 1) }
                    .buttonStyle(.borderedProminent)
                Spacer()
            }
        case .habitTracker:
            Button(design.habitCheckedDate == NeedgetsStore.todayKey() ? "Đã đánh dấu hôm nay ✓" : "Đánh dấu hoàn thành hôm nay") {
                store.toggleHabit(widgetID: design.id)
            }
            .buttonStyle(.borderedProminent)
        case .moodLog:
            HStack(spacing: 10) {
                ForEach([("😊", "Bình yên"), ("🔥", "Hứng khởi"), ("😴", "Mệt mỏi"), ("🌧️", "Trầm lắng")], id: \.0) { pair in
                    Button(pair.0) {
                        store.setMood(widgetID: design.id, emoji: pair.0, label: pair.1)
                    }
                    .font(.title3)
                    .padding(6)
                    .background(design.moodEmoji == pair.0 ? Color(hex: 0xC83E2B).opacity(0.2) : Color.clear)
                    .clipShape(Circle())
                }
            }
        case .todoList:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(design.tasks) { item in
                        Button {
                            store.toggleTask(widgetID: design.id, taskID: item.id)
                        } label: {
                            Label(item.title, systemImage: item.isDone ? "checkmark.circle.fill" : "circle")
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(.tertiarySystemFill))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        case .focusTimer, .kidsTimer:
            HStack {
                Button("Bắt đầu \(design.focusMinutes) phút (+Chuông)") {
                    var updated = design
                    updated.focusEndDate = Date().addingTimeInterval(TimeInterval(design.focusMinutes * 60))
                    store.updateWidget(updated)
                    SystemDataManager.shared.scheduleTimerNotification(
                        title: design.title,
                        body: "Đã hết \(design.focusMinutes) phút hẹn giờ!",
                        seconds: design.focusMinutes * 60
                    )
                }
                .buttonStyle(.borderedProminent)
                if design.focusEndDate != nil {
                    Button("Dừng") {
                        var updated = design
                        updated.focusEndDate = nil
                        store.updateWidget(updated)
                    }
                    .buttonStyle(.bordered)
                }
            }
        case .musicPlayer:
            HStack(spacing: 12) {
                Button { SystemDataManager.shared.previousTrack() } label: { Image(systemName: "backward.fill") }
                    .buttonStyle(.bordered)
                Button { SystemDataManager.shared.toggleMusicPlayPause() } label: { Label("Phát / Dừng", systemImage: "playpause.fill") }
                    .buttonStyle(.borderedProminent)
                Button { SystemDataManager.shared.nextTrack() } label: { Image(systemName: "forward.fill") }
                    .buttonStyle(.bordered)
            }
        case .vocabCard:
            Button {
                let daily = FengShuiEngine.wordOfTheDay()
                let word = (design.vocabFront == "Serendipity" || design.vocabFront.isEmpty) ? daily.word : design.vocabFront
                SystemDataManager.shared.speakEnglish(word)
            } label: {
                Label("Nghe phát âm tiếng Anh", systemImage: "speaker.wave.2.fill")
            }
            .buttonStyle(.borderedProminent)
        case .healthSteps:
            Button {
                SystemDataManager.shared.requestHealthAccess()
            } label: {
                Label("Đồng bộ bước chân từ Sức khỏe", systemImage: "heart.fill")
            }
            .buttonStyle(.borderedProminent)
        default:
            EmptyView()
        }
    }
}

struct WidgetEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: NeedgetsStore

    @State var design: WidgetDesign
    let isNew: Bool
    let onSave: (WidgetDesign) -> Void

    @State private var previewSize: WidgetPreviewSize = .medium
    @State private var newTaskTitle: String = ""
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var loadedUIImage: UIImage? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 10) {
                        Picker("Cỡ", selection: $previewSize) {
                            ForEach(WidgetPreviewSize.allCases) { sz in
                                Text(sz.rawValue).tag(sz)
                            }
                        }
                        .pickerStyle(.segmented)

                        WidgetRendererView(
                            design: design,
                            date: Date(),
                            weather: store.weather,
                            useVNAQI: store.useVNAQI,
                            sizeClass: previewSize,
                            photoImage: loadedUIImage
                        )
                        .frame(
                            width: previewSize == .small ? 162 : nil,
                            height: previewSize == .large ? 300 : 162
                        )
                        .frame(maxWidth: previewSize == .small ? nil : .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                    }
                    .padding(.vertical, 6)
                }

                Section("Cơ bản & Giao diện") {
                    TextField("Tên tiện ích", text: $design.title)
                    Picker("Bảng màu", selection: $design.palette) {
                        ForEach(NeedgetsPalette.allCases) { p in
                            Text(p.displayName).tag(p)
                        }
                    }
                    Picker("Phông chữ", selection: $design.fontStyle) {
                        ForEach(NeedgetsFontStyle.allCases) { f in
                            Text(f.displayName).tag(f)
                        }
                    }
                }

                // Kind-specific sections
                kindSpecificSections

                Section("Khi chạm vào tiện ích (On Tap)") {
                    Picker("Hành động", selection: $design.tapAction) {
                        ForEach(WidgetTapAction.allCases) { act in
                            Text(act.title).tag(act)
                        }
                    }
                    if design.tapAction == .openURL {
                        TextField("https://example.com hoặc spotify:", text: $design.customURL)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                    } else if design.tapAction == .runShortcut {
                        TextField("Tên Phím tắt (Shortcuts)", text: $design.shortcutName)
                    }
                }
            }
            .navigationTitle(isNew ? "Tùy chỉnh & Thêm" : "Chỉnh sửa tiện ích")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        onSave(design)
                        dismiss()
                    }
                    .bold()
                }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run {
                            loadedUIImage = img
                            if let name = store.savePhoto(img) {
                                design.photoFileName = name
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var kindSpecificSections: some View {
        switch design.kind {
        case .lunarCalendar, .monthCalendar:
            Section("Lịch Âm") {
                Toggle("Hiển thị ngày Âm lịch", isOn: $design.showLunar)
                Toggle("Hiển thị Giờ Hoàng Đạo", isOn: $design.showLuckyHours)
            }
        case .countdown, .pregnancy, .renewal:
            Section("Ngày mục tiêu") {
                DatePicker("Ngày đích", selection: $design.targetDate, displayedComponents: .date)
                if design.kind == .renewal {
                    TextField("Chi phí (VD: 79.000đ/tháng)", text: $design.renewalPrice)
                }
            }
        case .daysSince:
            Section("Ngày bắt đầu") {
                DatePicker("Từ ngày", selection: $design.startDate, displayedComponents: .date)
            }
        case .workday:
            Section("Giờ làm việc") {
                Stepper("Bắt đầu: \(design.workdayStartHour):00", value: $design.workdayStartHour, in: 0...23)
                Stepper("Kết thúc: \(design.workdayEndHour):00", value: $design.workdayEndHour, in: 0...23)
            }
        case .todoList:
            Section("Danh sách việc cần làm") {
                ForEach($design.tasks) { $task in
                    HStack {
                        Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                            .onTapGesture { task.isDone.toggle() }
                        TextField("Công việc", text: $task.title)
                    }
                }
                .onDelete { offsets in
                    design.tasks.remove(atOffsets: offsets)
                }
                HStack {
                    TextField("Thêm việc mới...", text: $newTaskTitle)
                    Button("Thêm") {
                        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        design.tasks.append(NeedgetsTaskItem(title: trimmed))
                        newTaskTitle = ""
                    }
                }
            }
        case .waterTally:
            Section("Bộ đếm") {
                Stepper("Hiện tại: \(design.counterValue)", value: $design.counterValue, in: 0...999)
                Stepper("Mục tiêu: \(design.counterGoal)", value: $design.counterGoal, in: 1...999)
                TextField("Đơn vị (VD: ly nước)", text: $design.counterLabel)
            }
        case .quoteCard, .stickyNote:
            Section("Nội dung") {
                TextEditor(text: $design.noteText)
                    .frame(minHeight: 90)
            }
        case .vocabCard:
            Section("Thẻ từ vựng") {
                TextField("Từ vựng", text: $design.vocabFront)
                TextField("Nghĩa tiếng Việt", text: $design.vocabBack)
            }
        case .greeting, .healthSteps:
            Section("Cá nhân hóa") {
                TextField("Tên của bạn", text: $design.userName)
                if design.kind == .healthSteps {
                    Stepper("Mục tiêu bước: \(design.stepGoal)", value: $design.stepGoal, in: 1000...30000, step: 500)
                }
            }
        case .photoFrame:
            Section("Ảnh nền") {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Label("Chọn ảnh từ Thư viện", systemImage: "photo.on.rectangle")
                }
            }
        case .customCanvas:
            Section("Phần tử tự thiết kế (Tokens: {lunar}, {canChi}, {time}, {date}, {weekday}, {greeting}, {yearProgress})") {
                ForEach($design.customElements) { $el in
                    VStack(alignment: .leading, spacing: 6) {
                        TextField("Nội dung / Token", text: $el.text)
                        HStack {
                            Text("Cỡ \(Int(el.fontSize))")
                                .font(.caption)
                            Slider(value: $el.fontSize, in: 10...48, step: 1)
                        }
                        HStack {
                            Text("X").font(.caption)
                            Slider(value: $el.x, in: 0.1...0.9)
                            Text("Y").font(.caption)
                            Slider(value: $el.y, in: 0.1...0.9)
                        }
                        Toggle("Dùng màu nhấn", isOn: $el.useAccentColor)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { offsets in
                    design.customElements.remove(atOffsets: offsets)
                }
                Button("Thêm dòng chữ / Token") {
                    design.customElements.append(
                        CustomCanvasElement(kind: .text, text: "ÂL {lunar}", fontSize: 16, x: 0.5, y: 0.5)
                    )
                }
            }
        case .focusTimer, .kidsTimer:
            Section("Thời lượng hẹn giờ") {
                Stepper("Số phút: \(design.focusMinutes) phút", value: $design.focusMinutes, in: 1...180)
            }
        default:
            EmptyView()
        }
    }
}
