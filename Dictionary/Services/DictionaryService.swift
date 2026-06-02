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
            let key = WordNormalizer.normalize(entry.word)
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
        entriesByWord[WordNormalizer.normalize(word)]
    }
}

struct DictionaryLookupResolver {
    let localDictionary: DictionaryService?
    let onlineDictionary: OnlineDictionaryService

    init(
        localDictionary: DictionaryService?,
        onlineDictionary: OnlineDictionaryService = OnlineDictionaryService()
    ) {
        self.localDictionary = localDictionary
        self.onlineDictionary = onlineDictionary
    }

    func lookup(_ word: String) async -> DictionaryLookupEntry? {
        if let entry = localDictionary?.lookup(word) {
            return entry
        }

        return try? await onlineDictionary.lookup(word)
    }
}

struct OnlineDictionaryService {
    private let baseURL = URL(string: "https://api.dictionaryapi.dev/api/v2/entries/en/")!
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func lookup(_ word: String) async throws -> DictionaryLookupEntry {
        let normalizedWord = WordNormalizer.normalize(word)
        guard !normalizedWord.isEmpty,
              let encodedWord = normalizedWord.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            throw OnlineDictionaryError.invalidWord
        }

        let url = baseURL.appending(path: encodedWord)
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw OnlineDictionaryError.lookupFailed
        }

        return try Self.parseLookupEntry(from: data, fallbackWord: normalizedWord)
    }

    static func parseLookupEntry(from data: Data, fallbackWord: String) throws -> DictionaryLookupEntry {
        let entries = try JSONDecoder().decode([FreeDictionaryEntry].self, from: data)
        guard let entry = entries.first else {
            throw OnlineDictionaryError.lookupFailed
        }

        let phonetic = entry.phonetic
            ?? entry.phonetics.compactMap(\.text).first
            ?? ""
        let meaning = entry.meanings.first
        let definition = meaning?.definitions.first?.definition ?? ""

        return DictionaryLookupEntry(
            word: entry.word.isEmpty ? fallbackWord : entry.word,
            phonetic: phonetic,
            chineseMeaning: definition.isEmpty ? "" : "英文释义：\(definition)",
            partOfSpeech: meaning?.partOfSpeech ?? ""
        )
    }
}

enum OnlineDictionaryError: Error {
    case invalidWord
    case lookupFailed
}

private struct FreeDictionaryEntry: Decodable {
    let word: String
    let phonetic: String?
    let phonetics: [FreeDictionaryPhonetic]
    let meanings: [FreeDictionaryMeaning]

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        word = try container.decodeIfPresent(String.self, forKey: .word) ?? ""
        phonetic = try container.decodeIfPresent(String.self, forKey: .phonetic)
        phonetics = try container.decodeIfPresent([FreeDictionaryPhonetic].self, forKey: .phonetics) ?? []
        meanings = try container.decodeIfPresent([FreeDictionaryMeaning].self, forKey: .meanings) ?? []
    }

    private enum CodingKeys: String, CodingKey {
        case word
        case phonetic
        case phonetics
        case meanings
    }
}

private struct FreeDictionaryPhonetic: Decodable {
    let text: String?
}

private struct FreeDictionaryMeaning: Decodable {
    let partOfSpeech: String
    let definitions: [FreeDictionaryDefinition]
}

private struct FreeDictionaryDefinition: Decodable {
    let definition: String
}
