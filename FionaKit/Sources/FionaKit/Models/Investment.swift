import Foundation

public enum AssetClass: String, Codable, CaseIterable, Sendable, Identifiable {
    case stock, etf, mutualFund, bond, crypto, cash, other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .stock: "Stocks"
        case .etf: "ETFs"
        case .mutualFund: "Mutual Funds"
        case .bond: "Bonds"
        case .crypto: "Crypto"
        case .cash: "Cash"
        case .other: "Other"
        }
    }

    public var colorHex: String {
        switch self {
        case .stock: "2563EB"
        case .etf: "10B981"
        case .mutualFund: "8B5CF6"
        case .bond: "F59E0B"
        case .crypto: "F97316"
        case .cash: "64748B"
        case .other: "94A3B8"
        }
    }
}

public enum MarketSector: String, Codable, CaseIterable, Sendable, Identifiable {
    case technology, healthcare, financials, consumer, energy, industrials
    case utilities, realEstate, communication, materials, diversified, other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .technology: "Technology"
        case .healthcare: "Healthcare"
        case .financials: "Financials"
        case .consumer: "Consumer"
        case .energy: "Energy"
        case .industrials: "Industrials"
        case .utilities: "Utilities"
        case .realEstate: "Real Estate"
        case .communication: "Communication Services"
        case .materials: "Materials"
        case .diversified: "Diversified"
        case .other: "Other"
        }
    }

    public var colorHex: String {
        switch self {
        case .technology: "2563EB"
        case .healthcare: "EF4444"
        case .financials: "10B981"
        case .consumer: "F59E0B"
        case .energy: "8B5CF6"
        case .industrials: "64748B"
        case .utilities: "06B6D4"
        case .realEstate: "EC4899"
        case .communication: "14B8A6"
        case .materials: "A16207"
        case .diversified: "6366F1"
        case .other: "94A3B8"
        }
    }
}

public struct Holding: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var symbol: String
    public var name: String
    public var shares: Decimal
    public var costBasisPerShare: Money
    public var currentPrice: Money
    public var previousClose: Money
    public var assetClass: AssetClass
    public var sector: MarketSector
    public var dividendYield: Double

    public init(
        id: UUID = UUID(),
        symbol: String,
        name: String,
        shares: Decimal,
        costBasisPerShare: Money,
        currentPrice: Money,
        previousClose: Money,
        assetClass: AssetClass,
        sector: MarketSector,
        dividendYield: Double = 0
    ) {
        self.id = id
        self.symbol = symbol
        self.name = name
        self.shares = shares
        self.costBasisPerShare = costBasisPerShare
        self.currentPrice = currentPrice
        self.previousClose = previousClose
        self.assetClass = assetClass
        self.sector = sector
        self.dividendYield = dividendYield
    }

    public var marketValue: Money { currentPrice * shares }
    public var costBasis: Money { costBasisPerShare * shares }
    public var totalGain: Money { marketValue - costBasis }
    public var dayGain: Money { (currentPrice - previousClose) * shares }

    public var totalReturnPercent: Double {
        guard costBasis.amount != 0 else { return 0 }
        return (totalGain.amount / costBasis.amount).doubleValue * 100
    }

    public var dayReturnPercent: Double {
        guard previousClose.amount != 0 else { return 0 }
        return ((currentPrice.amount - previousClose.amount) / previousClose.amount).doubleValue * 100
    }

    public var estimatedAnnualDividend: Money {
        marketValue * Decimal(dividendYield / 100)
    }
}

public struct PricePoint: Identifiable, Hashable, Codable, Sendable {
    public var id: Date { date }
    public let date: Date
    public let value: Money

    public init(date: Date, value: Money) {
        self.date = date
        self.value = value
    }
}

public enum ChartRange: String, CaseIterable, Identifiable, Sendable {
    case day = "1D", week = "1W", month = "1M", threeMonths = "3M", year = "1Y", all = "ALL"

    public var id: String { rawValue }

    public var days: Int {
        switch self {
        case .day: 1
        case .week: 7
        case .month: 30
        case .threeMonths: 90
        case .year: 365
        case .all: 1095
        }
    }
}
