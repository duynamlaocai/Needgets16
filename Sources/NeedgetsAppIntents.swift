import AppIntents
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum WallpaperIntentStyle: String, AppEnum {
    case lichBloc
    case lichBlocTranhKhac
    case artPoster
    case fengShui
    case agenda

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Mẫu hình nền Needgets"
    static var caseDisplayRepresentations: [WallpaperIntentStyle: DisplayRepresentation] = [
        .lichBloc: "Lịch Bloc cổ điển",
        .lichBlocTranhKhac: "Lịch Bloc tranh khắc (đổi mỗi sáng)",
        .artPoster: "Hình nền nghệ thuật + Âm lịch",
        .fengShui: "Phong thủy & Ngũ Hành",
        .agenda: "Lịch trình & Việc cần làm"
    ]
}

/// Native iOS 16 AppIntent for Shortcuts Automation:
/// "06:00 mỗi sáng -> Lấy hình nền Needgets -> Đặt hình nền Màn hình khóa"
struct GetDashboardWallpaperIntent: AppIntent {
    static var title: LocalizedStringResource = "Lấy hình nền Lịch Bloc hôm nay"
    static var description = IntentDescription("Vẽ hình nền Màn hình khóa Needgets (1179×2556) cập nhật ngày Âm lịch, Giờ Hoàng Đạo, tranh khắc và sự kiện hôm nay để tự động đặt hình nền mỗi sáng qua Phím tắt.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Kiểu bảng tin", default: .lichBlocTranhKhac)
    var style: WallpaperIntentStyle

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let store = NeedgetsStore.shared
        store.load()
        let live = LiveSystemSnapshot.load()
        let mode: WallpaperStudioMode = {
            switch style {
            case .lichBloc: return .lichBloc
            case .lichBlocTranhKhac: return .lichBlocWoodcut
            case .artPoster: return .artPoster
            case .fengShui: return .fengShui
            case .agenda: return .agenda
            }
        }()

        let targetSize = CGSize(width: 1179, height: 2556)
        let dailyArt = ArtWallpaperCatalog.dailyWoodcut(for: Date())
        let view = LockScreenWallpaperCanvasView(
            mode: mode,
            selectedArt: dailyArt,
            customPhoto: nil,
            config: store.wallpaperConfig,
            live: live,
            tasks: store.myWidgets.first(where: { $0.kind == .todoList })?.tasks ?? [],
            size: targetSize
        )
        .frame(width: targetSize.width, height: targetSize.height)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        guard let uiImage = renderer.uiImage, let pngData = uiImage.pngData() else {
            throw NSError(domain: "Needgets16", code: 1, userInfo: [NSLocalizedDescriptionKey: "Không thể vẽ hình nền hôm nay."])
        }

        let file = IntentFile(data: pngData, filename: "Needgets_LockScreen.png", type: .png)
        return .result(value: file)
    }
}

struct NeedgetsAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetDashboardWallpaperIntent(),
            phrases: [
                "Lấy hình nền lịch âm \(.applicationName)",
                "Cập nhật hình nền \(.applicationName)"
            ],
            shortTitle: "Hình nền Lịch Bloc",
            systemImageName: "calendar"
        )
    }
}
