import SwiftUI

struct AppRootView: View {
    @State private var selectedTab: AppTab = .capture

    var body: some View {
        TabView(selection: $selectedTab) {
            CaptureView {
                selectedTab = .wordbook
            }
                .tabItem {
                    Label("捕捉", systemImage: "camera.viewfinder")
                }
                .tag(AppTab.capture)

            WordbookView()
                .tabItem {
                    Label("单词本", systemImage: "books.vertical")
                }
                .tag(AppTab.wordbook)

            ReviewHomeView()
                .tabItem {
                    Label("复习", systemImage: "rectangle.on.rectangle")
                }
                .tag(AppTab.review)

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
    }
}

private enum AppTab {
    case capture
    case wordbook
    case review
    case settings
}

#Preview {
    AppRootView()
}
