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

    func testManualInputParserExtractsUniqueWordsInOrder() {
        let words = WordInputParser.extractWords(from: " Apple, banana\napple  can't co-operate 123 ")

        XCTAssertEqual(words, ["apple", "banana", "can't", "co-operate"])
    }
}
