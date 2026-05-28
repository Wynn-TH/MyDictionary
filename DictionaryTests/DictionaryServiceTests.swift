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
}
