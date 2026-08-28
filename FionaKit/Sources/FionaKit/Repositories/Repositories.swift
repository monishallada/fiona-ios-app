import Foundation

public enum FionaError: LocalizedError, Sendable {
    case notConnected
    case requestFailed(String)
    case unauthorized

    public var errorDescription: String? {
        switch self {
        case .notConnected: "No connected accounts yet."
        case .requestFailed(let reason): reason
        case .unauthorized: "Your session expired. Sign in again."
        }
    }
}

/// Every screen depends on one of these, never on a concrete data source.
/// Sub-projects 2–4 add live implementations (backend, Plaid, Claude) behind
/// the same signatures, so no screen changes when the data becomes real.

public protocol AccountRepository: Sendable {
    func accounts() async throws -> [Account]
    func netWorthHistory(range: ChartRange) async throws -> [PricePoint]
    func upcomingBills() async throws -> [Bill]
}

public protocol TransactionRepository: Sendable {
    func transactions(limit: Int?) async throws -> [FinancialTransaction]
    func transactions(for accountId: UUID) async throws -> [FinancialTransaction]
    func recategorize(_ transactionId: UUID, to category: TransactionCategory) async throws
}

public protocol GoalRepository: Sendable {
    func goals() async throws -> [Goal]
    func add(_ goal: Goal) async throws
}

public protocol BudgetRepository: Sendable {
    func budget() async throws -> Budget
    func setMethod(_ method: BudgetMethod) async throws -> Budget
}

public protocol InvestmentRepository: Sendable {
    func holdings() async throws -> [Holding]
    func performance(range: ChartRange) async throws -> [PricePoint]
    func watchlist() async throws -> [Holding]
}

public protocol CreditRepository: Sendable {
    func profile() async throws -> CreditProfile
    func scoreHistory() async throws -> [PricePoint]
}

public protocol DebtRepository: Sendable {
    func debts() async throws -> [Debt]
}

public protocol InsightRepository: Sendable {
    func insights() async throws -> [Insight]
    func spendingTrend(range: ChartRange) async throws -> [PricePoint]
}

public protocol PerkRepository: Sendable {
    func perks() async throws -> [Perk]
}

public protocol NotificationRepository: Sendable {
    func notifications() async throws -> [AppNotification]
}

public protocol ProfileRepository: Sendable {
    func profile() async throws -> UserProfile
}

/// The AI advisor. `MockAdvisorService` ships now; a Claude-backed
/// implementation slots in here without touching the chat UI.
public protocol AdvisorService: Sendable {
    func suggestedPrompts() -> [String]
    func reply(to message: String, history: [ChatMessage]) async throws -> String
}
