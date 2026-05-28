import Foundation
import SwiftData

enum ReviewResult: String, Codable, CaseIterable {
    case unknown
    case uncertain
    case known
}

@Model
final class ReviewState {
    var id: UUID
    var familiarityLevel: Int
    var reviewCount: Int
    var lastReviewedAt: Date?
    var nextReviewAt: Date
    var lastReviewResultRawValue: String?

    init(
        id: UUID = UUID(),
        familiarityLevel: Int = 0,
        reviewCount: Int = 0,
        lastReviewedAt: Date? = nil,
        nextReviewAt: Date = Date(),
        lastReviewResult: ReviewResult? = nil
    ) {
        self.id = id
        self.familiarityLevel = familiarityLevel
        self.reviewCount = reviewCount
        self.lastReviewedAt = lastReviewedAt
        self.nextReviewAt = nextReviewAt
        self.lastReviewResultRawValue = lastReviewResult?.rawValue
    }

    var lastReviewResult: ReviewResult? {
        get {
            guard let lastReviewResultRawValue else {
                return nil
            }

            return ReviewResult(rawValue: lastReviewResultRawValue)
        }
        set {
            lastReviewResultRawValue = newValue?.rawValue
        }
    }
}
