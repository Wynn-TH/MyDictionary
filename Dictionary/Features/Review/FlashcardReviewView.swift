import SwiftData
import SwiftUI

struct FlashcardReviewView: View {
    let words: [WordEntry]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var index = 0
    @State private var isRevealed = false

    private let scheduler = ReviewScheduler()

    var body: some View {
        VStack(spacing: 24) {
            if words.indices.contains(index) {
                let word = words[index]

                Text(word.word)
                    .font(.largeTitle.bold())

                Text(word.phonetic)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if isRevealed {
                    Text(word.chineseMeaning.isEmpty ? "释义待补全" : word.chineseMeaning)
                        .font(.title3)

                    Text(word.sourceContext)
                        .font(.body)
                        .foregroundStyle(.secondary)
                } else {
                    Button("显示释义") {
                        isRevealed = true
                    }
                    .buttonStyle(.bordered)
                }

                HStack {
                    reviewButton("不认识", result: .unknown, word: word)
                    reviewButton("模糊", result: .uncertain, word: word)
                    reviewButton("认识", result: .known, word: word)
                }
                .disabled(!isRevealed)
            } else {
                ContentUnavailableView("复习完成", systemImage: "checkmark.circle")

                Button("完成") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .navigationTitle("闪卡")
    }

    private func reviewButton(_ title: String, result: ReviewResult, word: WordEntry) -> some View {
        Button(title) {
            apply(result, to: word)
            index += 1
            isRevealed = false
        }
        .buttonStyle(.bordered)
    }

    private func apply(_ result: ReviewResult, to word: WordEntry) {
        let state: ReviewState

        if let existingState = word.reviewState {
            state = existingState
        } else {
            let newState = ReviewState()
            modelContext.insert(newState)
            word.reviewState = newState
            state = newState
        }

        scheduler.apply(result, to: state)
        word.updatedAt = Date()

        try? modelContext.save()
    }
}

#Preview {
    NavigationStack {
        FlashcardReviewView(
            words: [
                WordEntry(
                    word: "example",
                    phonetic: "/ɪɡˈzæmpəl/",
                    chineseMeaning: "例子",
                    sourceContext: "This is an example."
                )
            ]
        )
    }
}
