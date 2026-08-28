import Foundation

public enum BudgetMethod: String, Codable, CaseIterable, Sendable, Identifiable {
    case fiftyThirtyTwenty, zeroBased, envelope, aiGenerated, custom

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .fiftyThirtyTwenty: "50/30/20"
        case .zeroBased: "Zero-Based"
        case .envelope: "Envelope"
        case .aiGenerated: "AI Generated"
        case .custom: "Custom"
        }
    }

    public var explanation: String {
        switch self {
        case .fiftyThirtyTwenty: "50% needs, 30% wants, 20% savings and debt."
        case .zeroBased: "Every dollar of income is assigned a job."
        case .envelope: "Fixed spending allowance per category."
        case .aiGenerated: "FIONA sets targets from your actual spending."
        case .custom: "You set each category yourself."
        }
    }
}

public struct BudgetLine: Identifiable, Hashable, Codable, Sendable {
    public var id: String { category.rawValue }
    public var category: TransactionCategory
    public var budgeted: Money
    public var spent: Money

    public init(category: TransactionCategory, budgeted: Money, spent: Money) {
        self.category = category
        self.budgeted = budgeted
        self.spent = spent
    }

    public var remaining: Money { budgeted - spent }
    public var progress: Double { spent.fraction(of: budgeted) }
    public var percentUsed: Int { Int((progress * 100).rounded()) }
    public var isOverBudget: Bool { spent > budgeted }
}

public struct Budget: Hashable, Codable, Sendable {
    public var method: BudgetMethod
    public var monthlyIncome: Money
    public var lines: [BudgetLine]

    public init(method: BudgetMethod, monthlyIncome: Money, lines: [BudgetLine]) {
        self.method = method
        self.monthlyIncome = monthlyIncome
        self.lines = lines
    }

    public var totalBudgeted: Money { Money.sum(lines.map(\.budgeted)) }
    public var totalSpent: Money { Money.sum(lines.map(\.spent)) }
    public var remaining: Money { totalBudgeted - totalSpent }
    public var progress: Double { totalSpent.fraction(of: totalBudgeted) }
    public var percentUsed: Int { Int((progress * 100).rounded()) }
}
