import Foundation

public enum DebtKind: String, Codable, CaseIterable, Sendable {
    case creditCard, studentLoan, autoLoan, mortgage, personalLoan

    public var displayName: String {
        switch self {
        case .creditCard: "Credit Card"
        case .studentLoan: "Student Loan"
        case .autoLoan: "Auto Loan"
        case .mortgage: "Mortgage"
        case .personalLoan: "Personal Loan"
        }
    }

    public var symbolName: String {
        switch self {
        case .creditCard: "creditcard.fill"
        case .studentLoan: "graduationcap.fill"
        case .autoLoan: "car.fill"
        case .mortgage: "house.fill"
        case .personalLoan: "person.fill"
        }
    }
}

public struct Debt: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var kind: DebtKind
    /// Outstanding balance, stored positive.
    public var balance: Money
    /// Annual percentage rate, e.g. 22.99 for 22.99%.
    public var apr: Double
    public var minimumPayment: Money

    public init(
        id: UUID = UUID(),
        name: String,
        kind: DebtKind,
        balance: Money,
        apr: Double,
        minimumPayment: Money
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.balance = balance
        self.apr = apr
        self.minimumPayment = minimumPayment
    }

    public var monthlyRate: Decimal { Decimal(apr / 100 / 12) }
}

public enum PayoffStrategy: String, CaseIterable, Identifiable, Sendable {
    case avalanche, snowball, aiOptimized

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .avalanche: "Avalanche"
        case .snowball: "Snowball"
        case .aiOptimized: "AI Optimized"
        }
    }

    public var explanation: String {
        switch self {
        case .avalanche: "Highest interest rate first — saves the most money."
        case .snowball: "Smallest balance first — builds momentum fastest."
        case .aiOptimized: "Balances interest saved against early wins."
        }
    }
}

public struct PayoffPlan: Sendable {
    public var strategy: PayoffStrategy
    public var monthsToDebtFree: Int
    public var totalInterest: Money
    public var totalPaid: Money
    public var order: [Debt]
    public var payoffDate: Date?

    public init(
        strategy: PayoffStrategy,
        monthsToDebtFree: Int,
        totalInterest: Money,
        totalPaid: Money,
        order: [Debt],
        payoffDate: Date?
    ) {
        self.strategy = strategy
        self.monthsToDebtFree = monthsToDebtFree
        self.totalInterest = totalInterest
        self.totalPaid = totalPaid
        self.order = order
        self.payoffDate = payoffDate
    }
}
