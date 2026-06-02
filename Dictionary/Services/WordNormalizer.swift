import Foundation

enum WordNormalizer {
    static func normalize(_ word: String) -> String {
        word
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .precomposedStringWithCanonicalMapping
    }
}

enum WordInputParser {
    static func extractWords(from text: String) -> [String] {
        var words: [String] = []
        var seen: Set<String> = []
        var current = ""

        func flushCurrentWord() {
            let normalized = WordNormalizer.normalize(current)
                .trimmingCharacters(in: CharacterSet(charactersIn: "-'"))
            current = ""

            guard normalized.rangeOfCharacter(from: .letters) != nil,
                  seen.insert(normalized).inserted else {
                return
            }

            words.append(normalized)
        }

        for scalar in text.unicodeScalars {
            if CharacterSet.letters.contains(scalar)
                || scalar == "'"
                || scalar == "-" {
                current.unicodeScalars.append(scalar)
            } else {
                flushCurrentWord()
            }
        }

        flushCurrentWord()
        return words
    }
}
