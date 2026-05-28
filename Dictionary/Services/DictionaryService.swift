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
        entriesByWord = Dictionary(
            uniqueKeysWithValues: entries.map { ($0.word.lowercased(), $0) }
        )
    }

    static func bundled() throws -> DictionaryService {
        guard let url = Bundle.main.url(forResource: "local_dictionary", withExtension: "json") else {
            return try DictionaryService(data: Data("[]".utf8))
        }

        return try DictionaryService(data: Data(contentsOf: url))
    }

    func lookup(_ word: String) -> DictionaryLookupEntry? {
        entriesByWord[word.lowercased()]
    }
}
