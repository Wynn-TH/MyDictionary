import CoreGraphics
import Foundation
import SwiftData

@Model
final class RecognizedTextItem {
    var id: UUID
    var text: String
    var normalizedText: String
    var minX: Double
    var minY: Double
    var width: Double
    var height: Double
    var lineIndex: Int
    var contextBefore: String
    var contextAfter: String
    var confidence: Double
    var capturedImage: CapturedImage?

    init(
        id: UUID = UUID(),
        text: String,
        normalizedText: String? = nil,
        boundingBox: CGRect,
        lineIndex: Int = 0,
        contextBefore: String = "",
        contextAfter: String = "",
        confidence: Double = 0,
        capturedImage: CapturedImage? = nil
    ) {
        self.id = id
        self.text = text
        self.normalizedText = normalizedText ?? text.lowercased()
        self.minX = boundingBox.minX
        self.minY = boundingBox.minY
        self.width = boundingBox.width
        self.height = boundingBox.height
        self.lineIndex = lineIndex
        self.contextBefore = contextBefore
        self.contextAfter = contextAfter
        self.confidence = confidence
        self.capturedImage = capturedImage
    }

    var boundingBox: CGRect {
        CGRect(x: minX, y: minY, width: width, height: height)
    }
}
