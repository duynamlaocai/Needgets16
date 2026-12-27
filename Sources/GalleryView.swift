import SwiftUI

struct GalleryView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var selectedGroup: WidgetGroup? = nil
    @State private var previewSize: WidgetPreviewSize = .small
    @State private var editingPreset: WidgetDesign? = nil
    @State private var addedToast: String? = nil

    private let presets = NeedgetsStore.galleryPresets()

    private var filteredPresets: [WidgetDesign] {
        guard let group = selectedGroup else { return presets }
        return presets.filter { $0.kind.group == group }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Size Picker
                    Picker("Kích thước", selection: $previewSize) {
                        ForEach(WidgetPreviewSize.allCases) { sz in
                            Text(sz.rawValue).tag(sz)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)

                    // 8 Groups Horizontal Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            groupChip(title: "Tất cả", symbol: "sparkles", isSelected: selectedGroup == nil) {
                                selectedGroup = nil
                            }
                            ForEach(WidgetGroup.allCases) { g in
                                groupChip(title: g.title, symbol: g.sfSymbol, isSelected: selectedGroup == g) {
                                    selectedGroup = g
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Widget Cards Grid
                    let columns = previewSize == .small
                        ? [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
                        : [GridItem(.flexible())]

                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(filteredPresets) { preset in
                            VStack(spacing: 8) {
                                WidgetRendererView(
                                    design: preset,
                                    date: Date(),
                                    weather: store.weather,
                                    useVNAQI: store.useVNAQI,
                                    sizeClass: previewSize
                                )
                                .frame(
                                    width: previewSize == .small ? nil : min(UIScreen.main.bounds.width - 32, previewSize.frameSize.width),
                                    height: previewSize.frameSize.height
                                )
                                .frame(maxWidth: previewSize == .small ? .infinity : nil)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                                .onTapGesture {
                                    editingPreset = preset
                                }

                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(preset.title)
                                            .font(.caption.bold())
                                            .lineLimit(1)
                                        Text(preset.kind.displayName)
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Button {
                                        store.addWidget(preset)
                                        addedToast = "Đã thêm “\(preset.title)”"
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                                            addedToast = nil
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title3)
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Khám phá Needgets")
            .overlay(alignment: .bottom) {
                if let toast = addedToast {
                    Text(toast)
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.82))
                        .clipShape(Capsule())
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .sheet(item: $editingPreset) { preset in
                WidgetEditorView(design: preset, isNew: true) { saved in
                    store.addWidget(saved)
                }
            }
        }
    }

    private func groupChip(title: String, symbol: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.caption)
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? Color(hex: 0xC83E2B) : Color(.secondarySystemGroupedBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
