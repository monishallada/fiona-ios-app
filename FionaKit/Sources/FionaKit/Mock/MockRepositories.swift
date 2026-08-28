import Foundation

public struct MockAccountRepository: AccountRepository {
    public init() {}
    public func accounts() async throws -> [Account] { MockData.accounts }
    public func upcomingBills() async throws -> [Bill] { MockData.bills }

    public func netWorthHistory(range: ChartRange) async throws -> [PricePoint] {
        MockData.series(points: min(range.days, 180), start: 19_800, drift: 26, volatility: 260, seed: 7)
    }
}

public struct MockTransactionRepository: TransactionRepository {
    public init() {}

    public func transactions(limit: Int?) async throws -> [FinancialTransaction] {
        let all = MockData.transactions.sorted { $0.date > $1.date }
        guard let limit else { return all }
        return Array(all.prefix(limit))
    }

    public func transactions(for accountId: UUID) async throws -> [FinancialTransaction] {
        MockData.transactions.filter { $0.accountId == accountId }.sorted { $0.date > $1.date }
    }

    public func recategorize(_ transactionId: UUID, to category: TransactionCategory) async throws {}
}

public struct MockGoalRepository: GoalRepository {
    public init() {}
    public func goals() async throws -> [Goal] { MockData.goals }
    public func add(_ goal: Goal) async throws {}
}

public struct MockBudgetRepository: BudgetRepository {
    public init() {}
    public func budget() async throws -> Budget { MockData.budget }

    public func setMethod(_ method: BudgetMethod) async throws -> Budget {
        var budget = MockData.budget
        budget.method = method
        if method == .fiftyThirtyTwenty {
            // Re-target the needs/wants/savings buckets against the rule.
            let allocation = BudgetEngine.fiftyThirtyTwenty(income: budget.monthlyIncome)
            budget.lines = budget.lines.map { line in
                var updated = line
                if BudgetEngine.needs.contains(line.category) {
                    updated.budgeted = allocation.needs * Decimal(0.35)
                } else if BudgetEngine.wants.contains(line.category) {
                    updated.budgeted = allocation.wants * Decimal(0.4)
                }
                return updated
            }
        }
        return budget
    }
}

public struct MockInvestmentRepository: InvestmentRepository {
    public init() {}
    public func holdings() async throws -> [Holding] { MockData.holdings }
    public func watchlist() async throws -> [Holding] { MockData.watchlist }

    public func performance(range: ChartRange) async throws -> [PricePoint] {
        let start = PortfolioAnalytics.totalValue(MockData.holdings).doubleValue * 0.82
        return MockData.series(points: min(range.days, 180), start: start, drift: 22, volatility: 340, seed: 11)
    }
}

public struct MockCreditRepository: CreditRepository {
    public init() {}
    public func profile() async throws -> CreditProfile { MockData.creditProfile }

    public func scoreHistory() async throws -> [PricePoint] {
        MockData.series(points: 90, start: 705, drift: 0.42, volatility: 6, seed: 3)
    }
}

public struct MockDebtRepository: DebtRepository {
    public init() {}
    public func debts() async throws -> [Debt] { MockData.debts }
}

public struct MockInsightRepository: InsightRepository {
    public init() {}
    public func insights() async throws -> [Insight] { MockData.insights }

    public func spendingTrend(range: ChartRange) async throws -> [PricePoint] {
        MockData.series(points: min(range.days, 30), start: 1_150, drift: 4, volatility: 420, seed: 19)
    }
}

public struct MockPerkRepository: PerkRepository {
    public init() {}
    public func perks() async throws -> [Perk] { MockData.perks }
}

public struct MockNotificationRepository: NotificationRepository {
    public init() {}
    public func notifications() async throws -> [AppNotification] { MockData.notifications }
}

public struct MockProfileRepository: ProfileRepository {
    public init() {}
    public func profile() async throws -> UserProfile { MockData.user }
}
