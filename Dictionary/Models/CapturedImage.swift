import Foundation
import SwiftData

enum ImageSourceType: String, Codable, CaseIterable {
    case camera
    case photoLibrary
    case screenshot
    case other
}

@Model
final class CapturedImage {
    var id: UUID
    var createdAt: Date
    var sourceTypeRawValue: String
    var originalImagePath: String
    var thumbnailImagePath: String?
    var ocrCompletedAt: Date?
    var ocrRawText: String
    var recognitionLanguage: String

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        sourceType: ImageSourceType = .other,
        originalImagePath: String,
        thumbnailImagePath: String? = nil,
        ocrCompletedAt: Date? = nil,
        ocrRawText: String = "",
        recognitionLanguage: String = "en-US"
    ) {
        self.id = id
        self.createdAt = createdAt
        self.sourceTypeRawValue = sourceType.rawValue
        self.originalImagePath = originalImagePath
        self.thumbnailImagePath = thumbnailImagePath
        self.ocrCompletedAt = ocrCompletedAt
        self.ocrRawText = ocrRawText
        self.recognitionLanguage = recognitionLanguage
    }

    var sourceType: ImageSourceType {
        get {
            ImageSourceType(rawValue: sourceTypeRawValue) ?? .other
        }
        set {
            sourceTypeRawValue = newValue.rawValue
        }
    }
}
