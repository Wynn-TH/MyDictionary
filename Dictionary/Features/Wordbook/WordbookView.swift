import SwiftUI
import SwiftData

struct WordbookView: View {
    @Query(sort: \WordEntry.createdAt, order: .reverse) private var words: [WordEntry]
    @State private var searchText = ""

    private var filteredWords: [WordEntry] {
        WordbookFilter.filtered(words: words, searchText: searchText)
    }

    var body: some View {
        NavigationStack {
            List(filteredWords) { word in
                NavigationLink {
                    WordDetailView(word: word)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(word.word)
                            .font(.headline)

                        Text(word.phonetic.isEmpty ? "音标待补全" : word.phonetic)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text(word.chineseMeaning.isEmpty ? "释义待补全" : word.chineseMeaning)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("单词本")
            .searchable(text: $searchText, prompt: "搜索单词或释义")
        }
    }
}

enum WordbookFilter {
    static func filtered(words: [WordEntry], searchText: String) -> [WordEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return words
        }

        return words.filter { word in
            word.word.localizedCaseInsensitiveContains(query)
                || word.chineseMeaning.localizedCaseInsensitiveContains(query)
        }
    }
}

#Preview {
    WordbookView()
}
