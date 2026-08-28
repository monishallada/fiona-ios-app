import Foundation

public struct NetWorthBreakdown: Sendable {
    public let assets: Money
    public let liabilities: Money
    public let netWorth: Money

    public init(assets: Money, liabilities: Money, netWorth: Money) {
        self.assets = assets
        self.liabilities = liabilities
        self.netWorth = netWorth
    }
}

public enum NetWorthCalculator {
    /// Net worth from a set of accounts.
    ///
    /// Liability balances are stored negative, so `liabilities` is reported as a
    /// positive magnitude for display while the sum stays signed.
    public static func breakdown(for accounts: [Account]) -> NetWorthBreakdown {
        let assets = Money.sum(accounts.filter(\.isAsset).map(\.balance))
        let liabilitySum = Money.sum(accounts.filter { !$0.isAsset }.map(\.balance))
        return NetWorthBreakdown(
            assets: assets,
            liabilities: liabilitySum.magnitude,
            netWorth: assets + liabilitySum
        )
    }

    /// Percentage change between two net-worth figures.
    /// Returns `nil` when the earlier value is zero — percentage change from
    /// zero is undefined, and rendering "∞%" or "0%" would both mislead.
    public static func percentChange(from previous: Money, to current: Money) -> Double? {
        guard previous.amount != 0 else { return nil }
        return ((current.amount - previous.amount) / previous.amount.magnitudeDecimal).doubleValue * 100
    }
}

extension Decimal {
    var magnitudeDecimal: Decimal { self < 0 ? -self : self }
}
