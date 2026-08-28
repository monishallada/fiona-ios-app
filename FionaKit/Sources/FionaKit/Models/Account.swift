import Foundation

public enum AccountType: String, Codable, CaseIterable, Sendable {
    case checking, savings, creditCard, investment, retirement, loan, mortgage, crypto

    public var displayName: String {
        switch self {
        case .checking: "Checking"
        case .savings: "Savings"
        case .creditCard: "Credit Card"
        case .investment: "Investment"
        case .retirement: "Retirement"
        case .loan: "Loan"
        case .mortgage: "Mortgage"
        case .crypto: "Crypto"
        }
    }

    public var symbolName: String {
        switch self {
        case .checking: "building.columns.fill"
        case .savings: "banknote.fill"
        case .creditCard: "creditcard.fill"
        case .investment: "chart.line.uptrend.xyaxis"
        case .retirement: "sailboat.fill"
        case .loan: "doc.text.fill"
        case .mortgage: "house.fill"
        case .crypto: "bitcoinsign.circle.fill"
        }
    }

    /// Whether a positive balance in this account adds to net worth.
    /// Liability balances are stored as negative numbers, so this drives
    /// which side of the net-worth equation the account lands on.
    public var isAsset: Bool {
        switch self {
        case .checking, .savings, .investment, .retirement, .crypto: true
        case .creditCard, .loan, .mortgage: false
        }
    }
}

public struct Account: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var institution: String
    public var name: String
    public var type: AccountType
    public var mask: String
    public var balance: Money
    public var availableBalance: Money?
    public var brandHex: String
    public var isConnected: Bool

    public init(
        id: UUID = UUID(),
        institution: String,
        name: String,
        type: AccountType,
        mask: String,
        balance: Money,
        availableBalance: Money? = nil,
        brandHex: String,
        isConnected: Bool = true
    ) {
        self.id = id
        self.institution = institution
        self.name = name
        self.type = type
        self.mask = mask
        self.balance = balance
        self.availableBalance = availableBalance
        self.brandHex = brandHex
        self.isConnected = isConnected
    }

    public var isAsset: Bool { type.isAsset }
    public var maskedNumber: String { "•••• \(mask)" }
}
