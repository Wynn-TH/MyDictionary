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
}
