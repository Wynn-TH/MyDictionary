import CoreGraphics
import SwiftData
import XCTest
@testable import Dictionary

final class WordbookFilterTests: XCTestCase {
    func testFiltersByWordOrChineseMeaningCaseInsensitively() {
        let context = WordEntry(word: "Context", chineseMeaning: "上下文；语境")
        let capture = WordEntry(word: "capture", chineseMeaning: "捕捉；拍摄")
        let review = WordEntry(word: "review", chineseMeaning: "复习")

        XCTAssertEqual(
            WordbookFilter.filtered(words: [context, capture, review], searchText: "CAP").map(\.word),
            ["capture"]
        )
        XCTAssertEqual(
            WordbookFilter.filtered(words: [context, capture, review], searchText: "语境").map(\.word),
            ["Context"]
        )
        XCTAssertEqual(
            WordbookFilter.filtered(words: [context, capture, review], searchText: " ").map(\.word),
            ["Context", "capture", "review"]
        )
    }

    func testEmptyStateDistinguishesNoSavedWordsFromNoSearchResults() {
        let context = WordEntry(word: "context", chineseMeaning: "上下文；语境")

        XCTAssertEqual(
            WordbookEmptyState.state(words: [], filteredWords: [], searchText: ""),
            .noSavedWords
        )
        XCTAssertEqual(
            WordbookEmptyState.state(words: [context], filteredWords: [], searchText: "missing"),
            .noSearchResults
        )
        XCTAssertNil(
            WordbookEmptyState.state(words: [context], filteredWords: [context], searchText: "")
        )
    }

    func testDeleteRemovesWordAndOwnedReviewStateAndTextItem() throws {
        let context = try makeInMemoryContext()
        let reviewState = ReviewState()
        let textItem = RecognizedTextItem(
            text: "example",
            normalizedText: "example",
            boundingBox: CGRect(x: 0, y: 0, width: 1, height: 1),
            lineIndex: 0
        )
        let word = WordEntry(
            word: "example",
            sourceTextItem: textItem,
            reviewState: reviewState
        )

        context.insert(textItem)
        context.insert(reviewState)
        context.insert(word)
        try context.save()

        try WordbookFilter.delete(word, in: context)

        let words = try context.fetch(FetchDescriptor<WordEntry>())
        let reviewStates = try context.fetch(FetchDescriptor<ReviewState>())
        let textItems = try context.fetch(FetchDescriptor<RecognizedTextItem>())

        XCTAssertTrue(words.isEmpty)
        XCTAssertTrue(reviewStates.isEmpty)
        XCTAssertTrue(textItems.isEmpty)
    }

    private func makeInMemoryContext() throws -> ModelContext {
        let schema = Schema([
            CapturedImage.self,
            RecognizedTextItem.self,
            WordEntry.self,
            ReviewState.self,
            Tag.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ModelContext(container)
    }
}
