import SwiftUI

struct AppRootView: View {
    var body: some View {
        TabView {
            CaptureView()
                .tabItem {
                    Label("捕捉", systemImage: "camera.viewfinder")
                }

            WordbookView()
                .tabItem {
                    Label("单词本", systemImage: "books.vertical")
                }

            ReviewHomeView()
                .tabItem {
                    Label("复习", systemImage: "rectangle.on.rectangle")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
    }
}

#Preview {
    AppRootView()
}
