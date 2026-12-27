import SwiftUI
import WidgetKit

@main
struct Needgets16App: App {
    @StateObject private var store = NeedgetsStore.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .onAppear {
                    store.refreshWeather()
                }
                .onOpenURL { url in
                    store.handleDeepLink(url) { externalURL in
                        UIApplication.shared.open(externalURL)
                    }
                }
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            LunarCalendarDetailView()
                .tabItem {
                    Label("Lịch", systemImage: "calendar")
                }
                .tag(0)

            GalleryView()
                .tabItem {
                    Label("Khám phá", systemImage: "square.grid.2x2")
                }
                .tag(1)

            MyWidgetsView()
                .tabItem {
                    Label("Tiện ích", systemImage: "rectangle.stack.fill")
                }
                .tag(2)

            WallpaperStudioView()
                .tabItem {
                    Label("Hình nền", systemImage: "photo.artframe")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Cài đặt", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(Color(hex: 0xC83E2B))
        .onChange(of: store.selectedWidgetID) { newID in
            if newID != nil {
                selectedTab = 2
            }
        }
    }
}
