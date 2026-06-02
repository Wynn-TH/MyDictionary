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

    func testLookupNormalizesComposedAndDecomposedUnicode() throws {
        let data = """
        [
          {"word":"café","phonetic":"/kæˈfeɪ/","chineseMeaning":"咖啡馆","partOfSpeech":"n."},
          {"word":"cafe\u{301}","phonetic":"/second/","chineseMeaning":"第二条","partOfSpeech":"n."}
        ]
        """.data(using: .utf8)!
        let service = try DictionaryService(data: data)

        let entry = service.lookup("cafe\u{301}")

        XCTAssertEqual(entry?.word, "café")
        XCTAssertEqual(entry?.phonetic, "/kæˈfeɪ/")
        XCTAssertEqual(entry?.chineseMeaning, "咖啡馆")
    }

    func testBundledLoadsCommonDictionaryEntry() throws {
        let service = try DictionaryService.bundled()

        let entry = service.lookup("apple")

        XCTAssertEqual(entry?.word, "apple")
        XCTAssertEqual(entry?.phonetic, "/'æpl/")
        XCTAssertEqual(entry?.chineseMeaning, "n. 苹果, 家伙\n[医] 苹果")
        XCTAssertEqual(entry?.partOfSpeech, "n.")
    }

    func testOnlineDictionaryResponseParsesLookupEntry() throws {
        let data = """
        [
          {
            "word": "serendipity",
            "phonetic": "/ˌserənˈdɪpɪti/",
            "phonetics": [],
            "meanings": [
              {
                "partOfSpeech": "noun",
                "definitions": [
                  {"definition": "the occurrence of events by chance in a happy or beneficial way."}
                ]
              }
            ]
          }
        ]
        """.data(using: .utf8)!

        let entry = try OnlineDictionaryService.parseLookupEntry(from: data, fallbackWord: "serendipity")

        XCTAssertEqual(entry.word, "serendipity")
        XCTAssertEqual(entry.phonetic, "/ˌserənˈdɪpɪti/")
        XCTAssertEqual(entry.partOfSpeech, "noun")
        XCTAssertEqual(entry.chineseMeaning, "英文释义：the occurrence of events by chance in a happy or beneficial way.")
    }
}
