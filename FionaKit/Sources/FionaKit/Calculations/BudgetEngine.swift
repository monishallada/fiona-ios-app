import Foundation

public enum BudgetEngine {
    /// Categories the 50/30/20 rule treats as needs.
    static let needs: Set<TransactionCategory> = [
        .housing, .utilities, .food, .transportation, .insurance, .healthcare
    ]

    /// Categories the rule treats as wants.
    static let wants: Set<TransactionCategory> = [
        .dining, .shopping, .entertainment, .travel, .education
    ]

    /// Categories that count toward the savings/debt bucket.
    static let savingsAndDebt: Set<TransactionCategory> = [
        .savings, .investments, .debtPayments
    ]

    public struct Allocation: Sendable {
        public let needs: Money
        public let wants: Money
        public let savings: Money

        public init(needs: Money, wants: Money, savings: Money) {
            self.needs = needs
            self.wants = wants
            self.savings = savings
        }
    }

    /// The 50/30/20 split of a monthly income.
    public static func fiftyThirtyTwenty(income: Money) -> Allocation {
        Allocation(
            needs: income * Decimal(0.5),
            wants: income * Decimal(0.3),
            savings: income * Decimal(0.2)
        )
    }

    /// Total spent per category over a set of transactions.
    ///
    /// Income and hidden transactions are excluded; spending is stored negative
    /// so the magnitude is taken to give a positive "spent" figure.
    public static func spendByCategory(_ transactions: [FinancialTransaction]) -> [TransactionCategory: Money] {
        var totals: [TransactionCategory: Money] = [:]
        for transaction in transactions
        where !transaction.isIncome && !transaction.isHidden && transaction.category != .transfer {
            let current = totals[transaction.category] ?? .zero
            totals[transaction.category] = current + transaction.amount.magnitude
        }
        return totals
    }

    /// Total spending. Excludes income and internal transfers — moving money
    /// to your own savings account is not an expense, and counting it would
    /// both inflate spending and understate the savings rate.
    public static func totalSpend(_ transactions: [FinancialTransaction]) -> Money {
        Money.sum(
            transactions
                .filter { !$0.isIncome && !$0.isHidden && $0.category != .transfer }
                .map { $0.amount.magnitude }
        )
    }

    public static func totalIncome(_ transactions: [FinancialTransaction]) -> Money {
        Money.sum(transactions.filter { $0.isIncome && !$0.isHidden }.map(\.amount))
    }

    /// Suggests a budget from observed spending, nudging over-budget
    /// categories down by 10% rather than ratifying the overspend.
    public static func suggestBudget(
        income: Money,
        actualSpend: [TransactionCategory: Money]
    ) -> [BudgetLine] {
        actualSpend
            .sorted { $0.value > $1.value }
            .map { category, spent in
                BudgetLine(category: category, budgeted: spent * Decimal(0.9), spent: spent)
            }
    }
}
