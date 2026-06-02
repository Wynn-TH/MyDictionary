import SwiftUI
import SwiftData

struct WordbookView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \WordEntry.createdAt, order: .reverse) private var words: [WordEntry]
    @State private var searchText = ""
    @State private var deletionErrorMessage: String?

    private var filteredWords: [WordEntry] {
        WordbookFilter.filtered(words: words, searchText: searchText)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let emptyState {
                    ContentUnavailableView(
                        emptyState.title,
                        systemImage: emptyState.systemImage,
                        description: Text(emptyState.description)
                    )
                } else {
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
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                delete(word)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("单词本")
            .searchable(text: $searchText, prompt: "搜索单词或释义")
            .alert("删除失败", isPresented: deletionErrorBinding) {
                Button("好") {
                    deletionErrorMessage = nil
                }
            } message: {
                Text(deletionErrorMessage ?? "")
            }
        }
    }

    private var emptyState: WordbookEmptyState? {
        WordbookEmptyState.state(
            words: words,
            filteredWords: filteredWords,
            searchText: searchText
        )
    }

    private var deletionErrorBinding: Binding<Bool> {
        Binding {
            deletionErrorMessage != nil
        } set: { isPresented in
            if !isPresented {
                deletionErrorMessage = nil
            }
        }
    }

    private func delete(_ word: WordEntry) {
        do {
            try WordbookFilter.delete(word, in: modelContext)
        } catch {
            deletionErrorMessage = "请稍后重试。"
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

    static func delete(_ word: WordEntry, in modelContext: ModelContext) throws {
        let reviewState = word.reviewState
        let sourceTextItem = word.sourceTextItem

        modelContext.delete(word)

        if let reviewState {
            modelContext.delete(reviewState)
        }

        if let sourceTextItem {
            modelContext.delete(sourceTextItem)
        }

        try modelContext.save()
    }
}

enum WordbookEmptyState: Equatable {
    case noSavedWords
    case noSearchResults

    static func state(
        words: [WordEntry],
        filteredWords: [WordEntry],
        searchText: String
    ) -> WordbookEmptyState? {
        if words.isEmpty {
            return .noSavedWords
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty, filteredWords.isEmpty {
            return .noSearchResults
        }

        return nil
    }

    var title: String {
        switch self {
        case .noSavedWords:
            "还没有保存单词"
        case .noSearchResults:
            "没有找到匹配的单词"
        }
    }

    var description: String {
        switch self {
        case .noSavedWords:
            "从图片识别并保存单词后，会在这里显示。"
        case .noSearchResults:
            "换个关键词试试，或清空搜索查看全部单词。"
        }
    }

    var systemImage: String {
        switch self {
        case .noSavedWords:
            "book.closed"
        case .noSearchResults:
            "magnifyingglass"
        }
    }
}

#Preview {
    WordbookView()
}
