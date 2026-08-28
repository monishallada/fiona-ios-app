import Foundation

/// Currency amount backed by `Decimal`.
///
/// Binary floating point cannot represent values like 0.1 exactly, so summing
/// hundreds of transactions in `Double` accumulates visible cent-level drift.
/// Every monetary value in FIONA flows through this type instead.
public struct Money: Hashable, Codable, Sendable, Comparable {
    public var amount: Decimal
    public var currencyCode: String

    public init(_ amount: Decimal, currencyCode: String = "USD") {
        self.amount = amount
        self.currencyCode = currencyCode
    }

    public init(_ amount: Int, currencyCode: String = "USD") {
        self.init(Decimal(amount), currencyCode: currencyCode)
    }

    public static let zero = Money(0)

    public var isNegative: Bool { amount < 0 }
    public var magnitude: Money { Money(abs(amount), currencyCode: currencyCode) }
    public var doubleValue: Double { NSDecimalNumber(decimal: amount).doubleValue }

    public static func < (lhs: Money, rhs: Money) -> Bool { lhs.amount < rhs.amount }

    public static func + (lhs: Money, rhs: Money) -> Money {
        Money(lhs.amount + rhs.amount, currencyCode: lhs.currencyCode)
    }

    public static func - (lhs: Money, rhs: Money) -> Money {
        Money(lhs.amount - rhs.amount, currencyCode: lhs.currencyCode)
    }

    public static func * (lhs: Money, rhs: Decimal) -> Money {
        Money(lhs.amount * rhs, currencyCode: lhs.currencyCode)
    }

    public static func / (lhs: Money, rhs: Decimal) -> Money {
        guard rhs != 0 else { return .zero }
        return Money(lhs.amount / rhs, currencyCode: lhs.currencyCode)
    }

    public static prefix func - (value: Money) -> Money {
        Money(-value.amount, currencyCode: value.currencyCode)
    }

    public static func sum(_ values: [Money]) -> Money {
        values.reduce(Money.zero) { $0 + $1 }
    }

    /// Fraction of `total` this amount represents, clamped to 0...1.
    /// Returns 0 when the total is zero rather than dividing by it.
    public func fraction(of total: Money) -> Double {
        guard total.amount != 0 else { return 0 }
        let ratio = (amount / total.amount).doubleValue
        return Swift.min(Swift.max(ratio, 0), 1)
    }
}

extension Decimal {
    var doubleValue: Double { NSDecimalNumber(decimal: self).doubleValue }
}

// MARK: - Formatting

extension Money {
    /// "$3,240.50" — full precision, for detail rows and balances.
    public var formatted: String {
        let style = Decimal.FormatStyle.Currency(code: currencyCode)
            .precision(.fractionLength(2))
        return amount.formatted(style)
    }

    /// "+$2,850.00" / "-$87.64" — for transaction amounts where sign carries meaning.
    public var formattedSigned: String {
        let sign = amount > 0 ? "+" : (amount < 0 ? "-" : "")
        return sign + magnitude.formatted
    }

    /// "$24.5K" / "$1.2M" — for headline figures where width is constrained.
    public var formattedCompact: String {
        let value = abs(doubleValue)
        let sign = amount < 0 ? "-" : ""
        let symbol = currencyCode == "USD" ? "$" : ""
        switch value {
        case 1_000_000...:
            return "\(sign)\(symbol)\((value / 1_000_000).formatted(.number.precision(.fractionLength(1))))M"
        case 10_000...:
            return "\(sign)\(symbol)\((value / 1_000).formatted(.number.precision(.fractionLength(1))))K"
        default:
            return formatted
        }
    }

    /// "$24,530" — no cents, for large dashboard numbers.
    public var formattedWhole: String {
        let style = Decimal.FormatStyle.Currency(code: currencyCode)
            .precision(.fractionLength(0))
        return amount.formatted(style)
    }
}

extension Money: ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {
    public init(floatLiteral value: Double) {
        // Round-trip through a string so the literal's decimal form is preserved
        // rather than inheriting the binary approximation of the Double.
        self.init(Decimal(string: String(value)) ?? Decimal(value))
    }

    public init(integerLiteral value: Int) {
        self.init(Decimal(value))
    }
}
