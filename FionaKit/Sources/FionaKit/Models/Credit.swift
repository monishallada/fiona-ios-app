import Foundation

public struct CreditProfile: Hashable, Codable, Sendable {
    public var score: Int
    public var previousScore: Int
    /// Revolving balance divided by total limit, 0...1.
    public var utilization: Double
    /// Share of payments made on time, 0...1.
    public var onTimePaymentRate: Double
    public var averageAccountAgeMonths: Int
    public var openAccounts: Int
    public var hardInquiries: Int
    public var totalCreditLimit: Money
    public var totalRevolvingBalance: Money

    public init(
        score: Int,
        previousScore: Int,
        utilization: Double,
        onTimePaymentRate: Double,
        averageAccountAgeMonths: Int,
        openAccounts: Int,
        hardInquiries: Int,
        totalCreditLimit: Money,
        totalRevolvingBalance: Money
    ) {
        self.score = score
        self.previousScore = previousScore
        self.utilization = utilization
        self.onTimePaymentRate = onTimePaymentRate
        self.averageAccountAgeMonths = averageAccountAgeMonths
        self.openAccounts = openAccounts
        self.hardInquiries = hardInquiries
        self.totalCreditLimit = totalCreditLimit
        self.totalRevolvingBalance = totalRevolvingBalance
    }

    public var scoreChange: Int { score - previousScore }

    public var band: CreditBand {
        switch score {
        case ..<580: .poor
        case 580..<670: .fair
        case 670..<740: .good
        case 740..<800: .veryGood
        default: .exceptional
        }
    }

    public var averageAgeDescription: String {
        let years = averageAccountAgeMonths / 12
        let months = averageAccountAgeMonths % 12
        if years == 0 { return "\(months) mo" }
        return months == 0 ? "\(years) yr" : "\(years) yr \(months) mo"
    }
}

public enum CreditBand: String, Sendable {
    case poor, fair, good, veryGood, exceptional

    public var displayName: String {
        switch self {
        case .poor: "Poor"
        case .fair: "Fair"
        case .good: "Good"
        case .veryGood: "Very Good"
        case .exceptional: "Exceptional"
        }
    }

    public var colorHex: String {
        switch self {
        case .poor: "EF4444"
        case .fair: "F59E0B"
        case .good: "10B981"
        case .veryGood: "059669"
        case .exceptional: "047857"
        }
    }
}
