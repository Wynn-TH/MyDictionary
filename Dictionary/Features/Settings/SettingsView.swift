import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("AI 解释") {
                    Label("未启用", systemImage: "sparkles")
                    Text("当前版本先保证本地拍照、选词、单词本和复习稳定。AI 解释会作为可选联网功能接入。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("数据") {
                    Label("本地保存", systemImage: "iphone")
                    Label("iCloud 同步预留", systemImage: "icloud")
                }

                Section("词典") {
                    Label("本地词典", systemImage: "book")
                    Text("没有查到音标或释义时，单词仍可保存并手动编辑。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
        }
    }
}

#Preview {
    SettingsView()
}
