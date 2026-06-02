import SwiftData
import XCTest
@testable import Dictionary

final class FlashcardReviewViewTests: XCTestCase {
    func testReviewRecorderCreatesReviewStateAndPersistsResult() throws {
        let context = try makeInMemoryContext()
        let word = WordEntry(word: "example", chineseMeaning: "例子", sourceContext: "An example sentence.")
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let recorder = ReviewRecorder(scheduler: ReviewScheduler(calendar: Calendar(identifier: .gregorian)))

        context.insert(word)
        try recorder.record(.known, for: word, modelContext: context, now: now)

        XCTAssertNotNil(word.reviewState)
        XCTAssertEqual(word.reviewState?.lastReviewResult, .known)
        XCTAssertEqual(word.reviewState?.reviewCount, 1)
        XCTAssertEqual(word.reviewState?.familiarityLevel, 1)
        XCTAssertEqual(word.updatedAt, now)
    }

    func testReviewRecorderUpdatesExistingReviewState() throws {
        let context = try makeInMemoryContext()
        let state = ReviewState(familiarityLevel: 2, reviewCount: 4)
        let word = WordEntry(word: "example", reviewState: state)
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let recorder = ReviewRecorder(scheduler: ReviewScheduler(calendar: Calendar(identifier: .gregorian)))

        context.insert(word)
        try recorder.record(.known, for: word, modelContext: context, now: now)

        XCTAssertEqual(word.reviewState?.lastReviewResult, .known)
        XCTAssertEqual(word.reviewState?.reviewCount, 5)
        XCTAssertEqual(word.reviewState?.familiarityLevel, 3)
        XCTAssertEqual(word.reviewState?.nextReviewAt, Calendar(identifier: .gregorian).date(byAdding: .day, value: 14, to: now))
    }

    func testReviewRecorderThrowsAndRollsBackWhenSaveFails() throws {
        let context = try makeInMemoryContext()
        let word = WordEntry(word: "example")
        let recorder = ReviewRecorder()

        context.insert(word)

        XCTAssertThrowsError(
            try recorder.record(.unknown, for: word, modelContext: context) {
                throw FailingSaveError()
            }
        )

        XCTAssertNil(word.reviewState)
    }

    private func makeInMemoryContext() throws -> ModelContext {
        let schema = Schema([
            CapturedImage.self,
            RecognizedTextItem.self,
            WordEntry.self,
            ReviewState.self,
            Tag.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ModelContext(container)
    }
}

private struct FailingSaveError: Error {}
