import SwiftData
import SwiftUI

@main
struct DictionaryApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
        .modelContainer(for: [
            CapturedImage.self,
            RecognizedTextItem.self,
            WordEntry.self,
            ReviewState.self,
            Tag.self
        ])
    }
}
