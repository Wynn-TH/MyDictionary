import Foundation

struct DictionaryLookupEntry: Codable, Equatable {
    let word: String
    let phonetic: String
    let chineseMeaning: String
    let partOfSpeech: String
}

struct DictionaryService {
    private let entriesByWord: [String: DictionaryLookupEntry]

    init(data: Data) throws {
        let entries = try JSONDecoder().decode([DictionaryLookupEntry].self, from: data)
        var indexedEntries: [String: DictionaryLookupEntry] = [:]

        for entry in entries {
            let key = Self.normalized(entry.word)
            if indexedEntries[key] == nil {
                indexedEntries[key] = entry
            }
        }

        entriesByWord = indexedEntries
    }

    static func bundled() throws -> DictionaryService {
        guard let url = Bundle.main.url(forResource: "local_dictionary", withExtension: "json") else {
            return try DictionaryService(data: Data("[]".utf8))
        }

        return try DictionaryService(data: Data(contentsOf: url))
    }

    func lookup(_ word: String) -> DictionaryLookupEntry? {
        entriesByWord[Self.normalized(word)]
    }

    private static func normalized(_ word: String) -> String {
        word
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .precomposedStringWithCanonicalMapping
    }
}
