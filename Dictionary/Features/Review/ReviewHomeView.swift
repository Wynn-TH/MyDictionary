import SwiftData
import SwiftUI

struct ReviewHomeView: View {
    @Query private var words: [WordEntry]

    private var dueWords: [WordEntry] {
        let now = Date()

        return words.filter { word in
            guard let state = word.reviewState else {
                return true
            }

            return state.nextReviewAt <= now
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("今日待复习")
                    .font(.title2)

                Text("\(dueWords.count)")
                    .font(.system(size: 64, weight: .bold))

                NavigationLink {
                    FlashcardReviewView(words: dueWords)
                } label: {
                    Label("开始复习", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(dueWords.isEmpty)
            }
            .padding()
                .navigationTitle("复习")
        }
    }
}

#Preview {
    ReviewHomeView()
}
