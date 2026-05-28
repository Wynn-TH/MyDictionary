import Foundation
import SwiftData

@Model
final class WordEntry {
    var id: UUID
    var word: String
    var normalizedWord: String
    var phonetic: String
    var chineseMeaning: String
    var partOfSpeech: String
    var sourceContext: String
    var cropImagePath: String?
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    var capturedImage: CapturedImage?
    var sourceTextItem: RecognizedTextItem?
    var reviewState: ReviewState?
    var tags: [Tag]

    init(
        id: UUID = UUID(),
        word: String,
        phonetic: String = "",
        chineseMeaning: String = "",
        partOfSpeech: String = "",
        sourceContext: String = "",
        cropImagePath: String? = nil,
        notes: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        capturedImage: CapturedImage? = nil,
        sourceTextItem: RecognizedTextItem? = nil,
        reviewState: ReviewState? = nil,
        tags: [Tag] = []
    ) {
        self.id = id
        self.word = word
        self.normalizedWord = WordNormalizer.normalize(word)
        self.phonetic = phonetic
        self.chineseMeaning = chineseMeaning
        self.partOfSpeech = partOfSpeech
        self.sourceContext = sourceContext
        self.cropImagePath = cropImagePath
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.capturedImage = capturedImage
        self.sourceTextItem = sourceTextItem
        self.reviewState = reviewState
        self.tags = tags
    }
}
