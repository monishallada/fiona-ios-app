import Foundation

public enum TransactionCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    case housing, transportation, food, dining, shopping, entertainment
    case utilities, insurance, healthcare, education, travel
    case income, transfer, savings, investments, debtPayments, other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .housing: "Housing"
        case .transportation: "Transportation"
        case .food: "Food & Groceries"
        case .dining: "Dining Out"
        case .shopping: "Shopping"
        case .entertainment: "Entertainment"
        case .utilities: "Utilities"
        case .insurance: "Insurance"
        case .healthcare: "Healthcare"
        case .education: "Education"
        case .travel: "Travel"
        case .income: "Income"
        case .transfer: "Transfer"
        case .savings: "Savings"
        case .investments: "Investments"
        case .debtPayments: "Debt Payments"
        case .other: "Other"
        }
    }

    public var symbolName: String {
        switch self {
        case .housing: "house.fill"
        case .transportation: "car.fill"
        case .food: "cart.fill"
        case .dining: "fork.knife"
        case .shopping: "bag.fill"
        case .entertainment: "tv.fill"
        case .utilities: "bolt.fill"
        case .insurance: "shield.fill"
        case .healthcare: "cross.case.fill"
        case .education: "book.fill"
        case .travel: "airplane"
        case .income: "arrow.down.circle.fill"
        case .transfer: "arrow.left.arrow.right"
        case .savings: "banknote.fill"
        case .investments: "chart.pie.fill"
        case .debtPayments: "creditcard.fill"
        case .other: "ellipsis.circle.fill"
        }
    }

    public var colorHex: String {
        switch self {
        case .housing: "3B82F6"
        case .transportation: "F59E0B"
        case .food: "10B981"
        case .dining: "EF4444"
        case .shopping: "EC4899"
        case .entertainment: "8B5CF6"
        case .utilities: "06B6D4"
        case .insurance: "6366F1"
        case .healthcare: "F43F5E"
        case .education: "14B8A6"
        case .travel: "0EA5E9"
        case .income: "22C55E"
        case .transfer: "64748B"
        case .savings: "84CC16"
        case .investments: "A855F7"
        case .debtPayments: "DC2626"
        case .other: "94A3B8"
        }
    }

    /// Categories a user actually budgets against — excludes income and
    /// internal transfers, which would otherwise double-count in a budget.
    public static var budgetable: [TransactionCategory] {
        allCases.filter { $0 != .income && $0 != .transfer }
    }
}

public struct FinancialTransaction: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var merchant: String
    public var date: Date
    /// Negative for spending, positive for income.
    public var amount: Money
    public var category: TransactionCategory
    public var accountId: UUID
    public var isRecurring: Bool
    public var isPending: Bool
    public var isBusinessExpense: Bool
    public var isHidden: Bool

    public init(
        id: UUID = UUID(),
        merchant: String,
        date: Date,
        amount: Money,
        category: TransactionCategory,
        accountId: UUID,
        isRecurring: Bool = false,
        isPending: Bool = false,
        isBusinessExpense: Bool = false,
        isHidden: Bool = false
    ) {
        self.id = id
        self.merchant = merchant
        self.date = date
        self.amount = amount
        self.category = category
        self.accountId = accountId
        self.isRecurring = isRecurring
        self.isPending = isPending
        self.isBusinessExpense = isBusinessExpense
        self.isHidden = isHidden
    }

    public var isIncome: Bool { amount.amount > 0 }
}
