import Foundation

struct AIExplanation: Equatable {
    let explanation: String
    let exampleSentence: String
    let memoryHint: String
}

protocol AIExplanationService {
    func explain(word: WordEntry) async throws -> AIExplanation
}

struct DisabledAIExplanationService: AIExplanationService {
    func explain(word: WordEntry) async throws -> AIExplanation {
        throw AIExplanationError.disabled
    }
}

enum AIExplanationError: Error, Equatable {
    case disabled
}
