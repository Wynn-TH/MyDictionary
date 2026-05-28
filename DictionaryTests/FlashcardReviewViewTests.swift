import XCTest
@testable import Dictionary

final class FlashcardReviewViewTests: XCTestCase {
    func testFlashcardReviewViewAcceptsWordsWithoutReviewState() {
        let word = WordEntry(word: "example", chineseMeaning: "例子", sourceContext: "An example sentence.")

        let view = FlashcardReviewView(words: [word])

        XCTAssertEqual(view.words.count, 1)
        XCTAssertNil(view.words[0].reviewState)
    }
}
