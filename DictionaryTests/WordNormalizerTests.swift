import XCTest
@testable import Dictionary

final class WordNormalizerTests: XCTestCase {
    func testNormalizeTrimsLowercasesAndPrecomposesUnicode() {
        XCTAssertEqual(WordNormalizer.normalize(" \nCafe\u{301}\t"), "café")
    }

    func testWordEntryUsesSharedNormalizer() {
        let entry = WordEntry(word: " \nCafe\u{301}\t")

        XCTAssertEqual(entry.normalizedWord, "café")
    }
}
