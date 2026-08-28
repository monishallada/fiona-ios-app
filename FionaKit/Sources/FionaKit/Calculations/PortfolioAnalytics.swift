import Foundation

public struct AllocationSlice: Identifiable, Sendable {
    public var id: String { label }
    public let label: String
    public let value: Money
    public let fraction: Double
    public let colorHex: String

    public init(label: String, value: Money, fraction: Double, colorHex: String) {
        self.label = label
        self.value = value
        self.fraction = fraction
        self.colorHex = colorHex
    }

    public var percent: Double { fraction * 100 }
}

public enum RiskLevel: String, Sendable {
    case conservative, moderate, aggressive

    public var displayName: String { rawValue.capitalized }

    public var colorHex: String {
        switch self {
        case .conservative: "10B981"
        case .moderate: "F59E0B"
        case .aggressive: "EF4444"
        }
    }
}

public enum PortfolioAnalytics {
    public static func totalValue(_ holdings: [Holding]) -> Money {
        Money.sum(holdings.map(\.marketValue))
    }

    public static func totalCostBasis(_ holdings: [Holding]) -> Money {
        Money.sum(holdings.map(\.costBasis))
    }

    public static func totalGain(_ holdings: [Holding]) -> Money {
        Money.sum(holdings.map(\.totalGain))
    }

    public static func dayGain(_ holdings: [Holding]) -> Money {
        Money.sum(holdings.map(\.dayGain))
    }

    public static func totalReturnPercent(_ holdings: [Holding]) -> Double {
        let basis = totalCostBasis(holdings)
        guard basis.amount != 0 else { return 0 }
        return (totalGain(holdings).amount / basis.amount).doubleValue * 100
    }

    public static func estimatedAnnualDividends(_ holdings: [Holding]) -> Money {
        Money.sum(holdings.map(\.estimatedAnnualDividend))
    }

    public static func dividendYield(_ holdings: [Holding]) -> Double {
        let value = totalValue(holdings)
        guard value.amount != 0 else { return 0 }
        return (estimatedAnnualDividends(holdings).amount / value.amount).doubleValue * 100
    }

    /// Compound annual growth rate. `nil` for periods under a month, where
    /// annualising a few days of movement produces a meaningless number.
    public static func annualizedReturn(_ holdings: [Holding], overMonths months: Int) -> Double? {
        guard months >= 1 else { return nil }
        let basis = totalCostBasis(holdings).doubleValue
        guard basis > 0 else { return nil }
        let ending = totalValue(holdings).doubleValue
        let years = Double(months) / 12
        guard years > 0 else { return nil }
        return (pow(ending / basis, 1 / years) - 1) * 100
    }

    public static func allocationByAssetClass(_ holdings: [Holding]) -> [AllocationSlice] {
        let total = totalValue(holdings)
        var buckets: [AssetClass: Money] = [:]
        for holding in holdings {
            buckets[holding.assetClass] = (buckets[holding.assetClass] ?? .zero) + holding.marketValue
        }
        return buckets
            .map { assetClass, value in
                AllocationSlice(
                    label: assetClass.displayName,
                    value: value,
                    fraction: value.fraction(of: total),
                    colorHex: assetClass.colorHex
                )
            }
            .sorted { $0.value > $1.value }
    }

    public static func allocationBySector(_ holdings: [Holding]) -> [AllocationSlice] {
        let total = totalValue(holdings)
        var buckets: [MarketSector: Money] = [:]
        for holding in holdings {
            buckets[holding.sector] = (buckets[holding.sector] ?? .zero) + holding.marketValue
        }
        return buckets
            .map { sector, value in
                AllocationSlice(
                    label: sector.displayName,
                    value: value,
                    fraction: value.fraction(of: total),
                    colorHex: sector.colorHex
                )
            }
            .sorted { $0.value > $1.value }
    }

    /// Diversification score from 0–100, derived from the Herfindahl index of
    /// position weights. A single-holding portfolio scores 0; many evenly
    /// weighted positions approach 100.
    public static func diversificationScore(_ holdings: [Holding]) -> Int {
        let total = totalValue(holdings)
        guard total.amount > 0, holdings.count > 1 else { return holdings.isEmpty ? 0 : 0 }
        let herfindahl = holdings.reduce(0.0) { partial, holding in
            let weight = holding.marketValue.fraction(of: total)
            return partial + weight * weight
        }
        let count = Double(holdings.count)
        // Normalise against the best achievable concentration for this count.
        let best = 1 / count
        guard herfindahl > best else { return 100 }
        let normalized = (1 - herfindahl) / (1 - best)
        return Int((normalized * 100).rounded())
    }

    /// Annualised standard deviation of a value series, expressed in percent.
    public static func volatility(_ series: [PricePoint]) -> Double {
        guard series.count > 2 else { return 0 }
        let values = series.map(\.value.doubleValue)
        var returns: [Double] = []
        for index in 1..<values.count where values[index - 1] != 0 {
            returns.append((values[index] - values[index - 1]) / values[index - 1])
        }
        guard returns.count > 1 else { return 0 }
        let mean = returns.reduce(0, +) / Double(returns.count)
        let variance = returns.reduce(0) { $0 + pow($1 - mean, 2) } / Double(returns.count - 1)
        return sqrt(variance) * sqrt(252) * 100
    }

    public static func riskLevel(_ holdings: [Holding]) -> RiskLevel {
        let total = totalValue(holdings)
        guard total.amount > 0 else { return .moderate }
        let risky = holdings
            .filter { $0.assetClass == .crypto || $0.assetClass == .stock }
            .map(\.marketValue)
        let share = Money.sum(risky).fraction(of: total)
        switch share {
        case ..<0.4: return .conservative
        case 0.4..<0.75: return .moderate
        default: return .aggressive
        }
    }

    public static func topHoldings(_ holdings: [Holding], limit: Int = 5) -> [Holding] {
        Array(holdings.sorted { $0.marketValue > $1.marketValue }.prefix(limit))
    }
}
