import XCTest
@testable import Dictionary

final class DictionaryServiceTests: XCTestCase {
    func testLookupReturnsCaseInsensitiveEntry() throws {
        let data = """
        [
          {"word":"context","phonetic":"/ˈkɑːntekst/","chineseMeaning":"上下文；语境","partOfSpeech":"n."}
        ]
        """.data(using: .utf8)!
        let service = try DictionaryService(data: data)

        let entry = service.lookup("Context")

        XCTAssertEqual(entry?.word, "context")
        XCTAssertEqual(entry?.phonetic, "/ˈkɑːntekst/")
        XCTAssertEqual(entry?.chineseMeaning, "上下文；语境")
    }

    func testMissingWordReturnsNil() throws {
        let data = "[]".data(using: .utf8)!
        let service = try DictionaryService(data: data)

        XCTAssertNil(service.lookup("missing"))
    }

    func testDuplicateWordsAfterNormalizationKeepFirstEntry() throws {
        let data = """
        [
          {"word":" context ","phonetic":"/first/","chineseMeaning":"第一条","partOfSpeech":"n."},
          {"word":"context","phonetic":"/second/","chineseMeaning":"第二条","partOfSpeech":"n."}
        ]
        """.data(using: .utf8)!

        let service = try DictionaryService(data: data)
        let entry = service.lookup("context")

        XCTAssertEqual(entry?.phonetic, "/first/")
        XCTAssertEqual(entry?.chineseMeaning, "第一条")
    }

    func testLookupTrimsSurroundingWhitespaceAndNewlines() throws {
        let data = """
        [
          {"word":"capture","phonetic":"/ˈkæptʃər/","chineseMeaning":"捕捉；拍摄；记录","partOfSpeech":"v./n."}
        ]
        """.data(using: .utf8)!
        let service = try DictionaryService(data: data)

        let entry = service.lookup(" \nCapture\t")

        XCTAssertEqual(entry?.word, "capture")
        XCTAssertEqual(entry?.phonetic, "/ˈkæptʃər/")
    }

    func testBundledLoadsContextFixture() throws {
        let service = try DictionaryService.bundled()

        let entry = service.lookup("context")

        XCTAssertEqual(entry?.word, "context")
        XCTAssertEqual(entry?.phonetic, "/ˈkɑːntekst/")
        XCTAssertEqual(entry?.chineseMeaning, "上下文；背景；语境")
        XCTAssertEqual(entry?.partOfSpeech, "n.")
    }
}
