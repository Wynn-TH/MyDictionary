import Foundation

struct ReviewScheduler {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func apply(_ result: ReviewResult, to state: ReviewState, now: Date = Date()) {
        state.reviewCount += 1
        state.lastReviewedAt = now
        state.lastReviewResult = result

        switch result {
        case .unknown:
            state.familiarityLevel = 0
            state.nextReviewAt = scheduledDate(days: 1, from: now)
        case .uncertain:
            state.familiarityLevel = max(1, state.familiarityLevel)
            state.nextReviewAt = scheduledDate(days: 3, from: now)
        case .known:
            state.familiarityLevel += 1
            state.nextReviewAt = scheduledDate(
                days: intervalForKnownResult(familiarityLevel: state.familiarityLevel),
                from: now
            )
        }
    }

    private func intervalForKnownResult(familiarityLevel: Int) -> Int {
        switch familiarityLevel {
        case 0...1:
            return 2
        case 2:
            return 7
        case 3:
            return 14
        case 4:
            return 30
        default:
            return 60
        }
    }

    private func scheduledDate(days: Int, from date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date) ?? date
    }
}
