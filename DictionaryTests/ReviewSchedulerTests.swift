import XCTest
@testable import Dictionary

final class ReviewSchedulerTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    func testUnknownSchedulesTomorrowAndLowersFamiliarity() {
        let calendar = Calendar(identifier: .gregorian)
        let state = ReviewState(familiarityLevel: 2, reviewCount: 3, nextReviewAt: now)
        let scheduler = ReviewScheduler(calendar: calendar)

        scheduler.apply(.unknown, to: state, now: now)

        XCTAssertEqual(state.familiarityLevel, 0)
        XCTAssertEqual(state.reviewCount, 4)
        XCTAssertEqual(state.lastReviewedAt, now)
        XCTAssertEqual(state.lastReviewResult, .unknown)
        XCTAssertEqual(state.nextReviewAt, calendar.date(byAdding: .day, value: 1, to: now))
    }

    func testUncertainSchedulesThreeDaysLater() {
        let calendar = Calendar(identifier: .gregorian)
        let state = ReviewState(familiarityLevel: 1, reviewCount: 1, nextReviewAt: now)
        let scheduler = ReviewScheduler(calendar: calendar)

        scheduler.apply(.uncertain, to: state, now: now)

        XCTAssertEqual(state.familiarityLevel, 1)
        XCTAssertEqual(state.reviewCount, 2)
        XCTAssertEqual(state.lastReviewedAt, now)
        XCTAssertEqual(state.lastReviewResult, .uncertain)
        XCTAssertEqual(state.nextReviewAt, calendar.date(byAdding: .day, value: 3, to: now))
    }

    func testKnownIncreasesIntervalByFamiliarity() {
        let calendar = Calendar(identifier: .gregorian)
        let state = ReviewState(familiarityLevel: 2, reviewCount: 4, nextReviewAt: now)
        let scheduler = ReviewScheduler(calendar: calendar)

        scheduler.apply(.known, to: state, now: now)

        XCTAssertEqual(state.familiarityLevel, 3)
        XCTAssertEqual(state.reviewCount, 5)
        XCTAssertEqual(state.lastReviewedAt, now)
        XCTAssertEqual(state.lastReviewResult, .known)
        XCTAssertEqual(state.nextReviewAt, calendar.date(byAdding: .day, value: 14, to: now))
    }
}
