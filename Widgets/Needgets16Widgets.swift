import WidgetKit
import SwiftUI

struct NeedgetsEntry: TimelineEntry {
    let date: Date
    let design: WidgetDesign
    let weather: WeatherSnapshot
    let useVNAQI: Bool
}

struct SlotTimelineProvider: TimelineProvider {
    let slotIndex: Int?
    let fallbackKind: WidgetKind

    func placeholder(in context: Context) -> NeedgetsEntry {
        NeedgetsEntry(
            date: Date(),
            design: WidgetDesign(title: "Lịch Vạn Niên", kind: fallbackKind, palette: .cinnabar, fontStyle: .serif),
            weather: .placeholder,
            useVNAQI: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NeedgetsEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NeedgetsEntry>) -> Void) {
        let now = Date()
        var entries: [NeedgetsEntry] = []
        for step in 0..<8 {
            if let nextDate = Calendar.current.date(byAdding: .minute, value: step * 15, to: now) {
                entries.append(makeEntry(for: nextDate))
            }
        }
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 2, to: now) ?? now.addingTimeInterval(7200)
        completion(Timeline(entries: entries, policy: .after(nextRefresh)))
    }

    private func makeEntry(for date: Date) -> NeedgetsEntry {
        let store = NeedgetsStore.shared
        store.load()
        let design: WidgetDesign
        if let idx = slotIndex {
            if idx < store.myWidgets.count {
                design = store.myWidgets[idx]
            } else {
                design = store.myWidgets.first ?? WidgetDesign(title: "Lịch Vạn Niên", kind: fallbackKind, palette: .cinnabar, fontStyle: .serif)
            }
        } else {
            design = store.myWidgets.first(where: { $0.kind == fallbackKind })
                ?? WidgetDesign(title: "Lịch Vạn Niên", kind: fallbackKind, palette: .cinnabar, fontStyle: .serif)
        }
        return NeedgetsEntry(date: date, design: design, weather: store.weather, useVNAQI: store.useVNAQI)
    }
}

struct NeedgetsWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: NeedgetsEntry

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                LockScreenWidgetView(design: entry.design, date: entry.date, isCircular: true)
                    .widgetAccentable()
                    .needgetsWidgetBackground { Color.clear }
            case .accessoryInline:
                LockScreenWidgetView(design: entry.design, date: entry.date, isInline: true)
                    .widgetAccentable()
                    .needgetsWidgetBackground { Color.clear }
            case .accessoryRectangular:
                LockScreenWidgetView(design: entry.design, date: entry.date)
                    .widgetAccentable()
                    .needgetsWidgetBackground { Color.clear }
            case .systemMedium:
                WidgetRendererView(
                    design: entry.design,
                    date: entry.date,
                    weather: entry.weather,
                    useVNAQI: entry.useVNAQI,
                    sizeClass: .medium
                )
                .needgetsWidgetBackground { entry.design.palette.gradient }
            case .systemLarge:
                WidgetRendererView(
                    design: entry.design,
                    date: entry.date,
                    weather: entry.weather,
                    useVNAQI: entry.useVNAQI,
                    sizeClass: .large
                )
                .needgetsWidgetBackground { entry.design.palette.gradient }
            default:
                WidgetRendererView(
                    design: entry.design,
                    date: entry.date,
                    weather: entry.weather,
                    useVNAQI: entry.useVNAQI,
                    sizeClass: .small
                )
                .needgetsWidgetBackground { entry.design.palette.gradient }
            }
        }
        .widgetURL(deepLinkURL(for: entry.design))
    }

    private func deepLinkURL(for design: WidgetDesign) -> URL? {
        switch design.tapAction {
        case .openURL:
            if let encoded = design.customURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), !encoded.isEmpty {
                return URL(string: "needgets16://open?url=\(encoded)")
            }
        case .runShortcut:
            if let encoded = design.shortcutName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), !encoded.isEmpty {
                return URL(string: "needgets16://shortcut?name=\(encoded)")
            }
        case .incrementCounter:
            return URL(string: "needgets16://counter/inc/\(design.id.uuidString)")
        case .decrementCounter:
            return URL(string: "needgets16://counter/dec/\(design.id.uuidString)")
        case .openNeedgets:
            break
        }
        return URL(string: "needgets16://widget/\(design.id.uuidString)")
    }
}

/// Primary widget supporting ALL iOS 16 Home Screen AND Lock Screen families.
struct NeedgetsLunarDedicatedWidget: Widget {
    let kind = "com.local.needgets16.lunar"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SlotTimelineProvider(slotIndex: nil, fallbackKind: .lunarCalendar)) { entry in
            NeedgetsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Lịch Âm Dương")
        .description("Lịch Vạn Niên, Can Chi & Giờ Hoàng Đạo cho Màn hình chính & Màn hình khóa.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

struct NeedgetsLockScreenWidget: Widget {
    let kind = "com.local.needgets16.lockscreen"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SlotTimelineProvider(slotIndex: nil, fallbackKind: .lunarCalendar)) { entry in
            NeedgetsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Âm Lịch Màn Hình Khóa")
        .description("Ngày Âm lịch, Can Chi và Giờ Hoàng Đạo trên Màn hình khóa iOS 16.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct NeedgetsSlot1Widget: Widget {
    let kind = "com.local.needgets16.slot1"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SlotTimelineProvider(slotIndex: 0, fallbackKind: .lunarCalendar)) { entry in
            NeedgetsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Needgets #1")
        .description("Hiển thị tiện ích vị trí #1 trong Tiện ích của tôi.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

struct NeedgetsSlot2Widget: Widget {
    let kind = "com.local.needgets16.slot2"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SlotTimelineProvider(slotIndex: 1, fallbackKind: .monthCalendar)) { entry in
            NeedgetsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Needgets #2")
        .description("Hiển thị tiện ích vị trí #2 trong Tiện ích của tôi.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct NeedgetsSlot3Widget: Widget {
    let kind = "com.local.needgets16.slot3"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SlotTimelineProvider(slotIndex: 2, fallbackKind: .tetCountdown)) { entry in
            NeedgetsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Needgets #3")
        .description("Hiển thị tiện ích vị trí #3 trong Tiện ích của tôi.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct Needgets16WidgetsBundle: WidgetBundle {
    var body: some Widget {
        NeedgetsLunarDedicatedWidget()
        NeedgetsLockScreenWidget()
        NeedgetsSlot1Widget()
        NeedgetsSlot2Widget()
        NeedgetsSlot3Widget()
    }
}
