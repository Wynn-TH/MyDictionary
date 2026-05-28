import SwiftData
import SwiftUI

struct WordDetailView: View {
    @Bindable var word: WordEntry

    private let imageStore = ImageFileStore()

    var body: some View {
        Form {
            Section("核心内容") {
                TextField("单词", text: $word.word)
                TextField("音标", text: $word.phonetic)
                TextField("释义", text: $word.chineseMeaning, axis: .vertical)
                    .lineLimit(2...6)
                TextField("词性", text: $word.partOfSpeech)
            }

            Section("来源") {
                TextField("来源上下文", text: $word.sourceContext, axis: .vertical)
                    .lineLimit(2...6)

                if let cropImage {
                    Image(uiImage: cropImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                } else {
                    ContentUnavailableView("暂无局部图片", systemImage: "photo")
                }
            }

            Section("AI") {
                Button("AI 补全释义") {}
                    .disabled(true)
                Text("AI 补全将在后续任务中接入。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(word.word)
    }

    private var cropImage: UIImage? {
        guard let path = word.cropImagePath else {
            return nil
        }

        return imageStore.loadImage(at: path)
    }
}

#Preview {
    NavigationStack {
        WordDetailView(
            word: WordEntry(
                word: "context",
                phonetic: "/ˈkɑːntekst/",
                chineseMeaning: "上下文；语境",
                partOfSpeech: "n.",
                sourceContext: "context"
            )
        )
    }
}
