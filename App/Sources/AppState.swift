import SwiftUI
import FionaKit

/// Async result of one screen's data load.
/// Every screen renders all four cases, so loading and failure are designed
/// states rather than afterthoughts.
enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)

    var value: Value? {
        if case .loaded(let value) = self { return value }
        return nil
    }
}

/// Holds the repository set the whole app reads through.
///
/// Swapping `Mock*` for live implementations here is the only change needed
/// when the backend, Plaid, and Claude land — no screen touches `MockData`.
@MainActor
final class AppEnvironment: ObservableObject {
    let accounts: any AccountRepository
    let transactions: any TransactionRepository
    let goals: any GoalRepository
    let budgets: any BudgetRepository
    let investments: any InvestmentRepository
    let credit: any CreditRepository
    let debts: any DebtRepository
    let insights: any InsightRepository
    let perks: any PerkRepository
    let notifications: any NotificationRepository
    let profiles: any ProfileRepository
    let advisor: any AdvisorService

    /// Skips onboarding when launched with `-startAuthenticated`, so UI tests
    /// and screenshot runs can reach the signed-in screens directly.
    @Published var isAuthenticated = ProcessInfo.processInfo.arguments.contains("-startAuthenticated")
    @Published var connectedInstitutions: [String] = []

    init(
        accounts: any AccountRepository = MockAccountRepository(),
        transactions: any TransactionRepository = MockTransactionRepository(),
        goals: any GoalRepository = MockGoalRepository(),
        budgets: any BudgetRepository = MockBudgetRepository(),
        investments: any InvestmentRepository = MockInvestmentRepository(),
        credit: any CreditRepository = MockCreditRepository(),
        debts: any DebtRepository = MockDebtRepository(),
        insights: any InsightRepository = MockInsightRepository(),
        perks: any PerkRepository = MockPerkRepository(),
        notifications: any NotificationRepository = MockNotificationRepository(),
        profiles: any ProfileRepository = MockProfileRepository(),
        advisor: any AdvisorService = MockAdvisorService()
    ) {
        self.accounts = accounts
        self.transactions = transactions
        self.goals = goals
        self.budgets = budgets
        self.investments = investments
        self.credit = credit
        self.debts = debts
        self.insights = insights
        self.perks = perks
        self.notifications = notifications
        self.profiles = profiles
        self.advisor = advisor
    }
}
