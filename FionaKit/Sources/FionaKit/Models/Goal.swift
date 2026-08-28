import Foundation

public struct Goal: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var target: Money
    public var current: Money
    public var monthlyContribution: Money
    public var colorHex: String
    public var symbolName: String

    public init(
        id: UUID = UUID(),
        name: String,
        target: Money,
        current: Money,
        monthlyContribution: Money,
        colorHex: String,
        symbolName: String
    ) {
        self.id = id
        self.name = name
        self.target = target
        self.current = current
        self.monthlyContribution = monthlyContribution
        self.colorHex = colorHex
        self.symbolName = symbolName
    }

    public var progress: Double { current.fraction(of: target) }
    public var percentComplete: Int { Int((progress * 100).rounded()) }
    public var remaining: Money { target - current }

    /// Months until the goal is funded at the current contribution rate.
    /// `nil` when the contribution is zero — the goal would never complete,
    /// and showing a date implies a promise the plan cannot keep.
    public var monthsToCompletion: Int? {
        guard monthlyContribution.amount > 0 else { return nil }
        if remaining.amount <= 0 { return 0 }
        let months = (remaining.amount / monthlyContribution.amount).doubleValue
        return Int(months.rounded(.up))
    }

    public func estimatedCompletion(from date: Date = Date()) -> Date? {
        guard let months = monthsToCompletion else { return nil }
        return Calendar.current.date(byAdding: .month, value: months, to: date)
    }
}
