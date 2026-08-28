import Foundation

public struct CashFlowProjection: Sendable {
    public let cashOnHand: Money
    public let upcomingBills: Money
    public let expectedIncome: Money
    public let projectedBalance: Money
    public let willGoNegative: Bool

    public init(
        cashOnHand: Money,
        upcomingBills: Money,
        expectedIncome: Money,
        projectedBalance: Money,
        willGoNegative: Bool
    ) {
        self.cashOnHand = cashOnHand
        self.upcomingBills = upcomingBills
        self.expectedIncome = expectedIncome
        self.projectedBalance = projectedBalance
        self.willGoNegative = willGoNegative
    }
}

public enum CashFlowProjector {
    /// Liquid cash across checking and savings.
    /// Investments are excluded — they are not spendable without settlement.
    public static func cashOnHand(for accounts: [Account]) -> Money {
        Money.sum(accounts.filter { $0.type == .checking || $0.type == .savings }.map(\.balance))
    }

    public static func project(
        accounts: [Account],
        bills: [Bill],
        expectedIncome: Money,
        through date: Date,
        now: Date = Date()
    ) -> CashFlowProjection {
        let cash = cashOnHand(for: accounts)
        let dueBills = bills.filter { $0.dueDate >= now && $0.dueDate <= date }
        let billTotal = Money.sum(dueBills.map(\.amount))
        let projected = cash - billTotal + expectedIncome
        return CashFlowProjection(
            cashOnHand: cash,
            upcomingBills: billTotal,
            expectedIncome: expectedIncome,
            projectedBalance: projected,
            willGoNegative: projected.amount < 0
        )
    }

    /// Months of expenses a cash reserve would cover.
    public static func runwayMonths(cash: Money, monthlyExpenses: Money) -> Double? {
        guard monthlyExpenses.amount > 0 else { return nil }
        return (cash.amount / monthlyExpenses.amount).doubleValue
    }
}
