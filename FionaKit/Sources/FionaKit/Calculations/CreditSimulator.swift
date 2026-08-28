import Foundation

public struct CreditSimulation: Sendable {
    public let projectedScore: Int
    public let delta: Int
    public let explanation: String

    public init(projectedScore: Int, delta: Int, explanation: String) {
        self.projectedScore = projectedScore
        self.delta = delta
        self.explanation = explanation
    }
}

public enum CreditAction: Identifiable, Hashable, Sendable {
    case payDownRevolving(Money)
    case openNewCard(limit: Money)
    case closeOldestCard
    case missPayment
    case hardInquiry

    public var id: String {
        switch self {
        case .payDownRevolving(let amount): "payDown-\(amount.amount)"
        case .openNewCard(let limit): "openCard-\(limit.amount)"
        case .closeOldestCard: "closeOldest"
        case .missPayment: "missPayment"
        case .hardInquiry: "hardInquiry"
        }
    }

    public var title: String {
        switch self {
        case .payDownRevolving(let amount): "Pay off \(amount.formattedWhole)"
        case .openNewCard(let limit): "Open a card with a \(limit.formattedWhole) limit"
        case .closeOldestCard: "Close your oldest card"
        case .missPayment: "Miss a payment"
        case .hardInquiry: "Apply for new credit"
        }
    }
}

/// Directional estimates of score movement.
///
/// Real bureau models are proprietary and unpublished; these weights approximate
/// documented FICO factor bands. Every result is an estimate, never a promise —
/// the UI must present it as such.
public enum CreditSimulator {
    public static func simulate(profile: CreditProfile, action: CreditAction) -> CreditSimulation {
        switch action {
        case .payDownRevolving(let amount):
            let newBalance = max(profile.totalRevolvingBalance.amount - amount.amount, 0)
            let newUtilization = profile.totalCreditLimit.amount > 0
                ? (newBalance / profile.totalCreditLimit.amount).doubleValue
                : 0
            let delta = utilizationImpact(from: profile.utilization, to: newUtilization)
            return CreditSimulation(
                projectedScore: clamp(profile.score + delta),
                delta: delta,
                explanation: "Utilization drops from \(percent(profile.utilization)) to \(percent(newUtilization))."
            )

        case .openNewCard(let limit):
            let newLimit = profile.totalCreditLimit.amount + limit.amount
            let newUtilization = newLimit > 0
                ? (profile.totalRevolvingBalance.amount / newLimit).doubleValue
                : 0
            // Lower utilization helps, but the inquiry and reduced average age hurt.
            let delta = utilizationImpact(from: profile.utilization, to: newUtilization) - 8
            return CreditSimulation(
                projectedScore: clamp(profile.score + delta),
                delta: delta,
                explanation: "More available credit lowers utilization, offset by a hard inquiry and a younger average account age."
            )

        case .closeOldestCard:
            return CreditSimulation(
                projectedScore: clamp(profile.score - 15),
                delta: -15,
                explanation: "Closing your oldest account shortens credit history and cuts available credit."
            )

        case .missPayment:
            // Payment history is the single heaviest factor; one miss is severe.
            let delta = profile.score > 750 ? -110 : -70
            return CreditSimulation(
                projectedScore: clamp(profile.score + delta),
                delta: delta,
                explanation: "Payment history is the largest scoring factor. A single missed payment stays on file for years."
            )

        case .hardInquiry:
            return CreditSimulation(
                projectedScore: clamp(profile.score - 5),
                delta: -5,
                explanation: "A hard inquiry typically costs a few points and fades within a year."
            )
        }
    }

    /// Utilization sits in bands; crossing 30% or 10% matters far more than
    /// small moves inside a band.
    private static func utilizationImpact(from old: Double, to new: Double) -> Int {
        Int((bandScore(new) - bandScore(old)).rounded())
    }

    private static func bandScore(_ utilization: Double) -> Double {
        switch utilization {
        case ..<0.10: 45
        case 0.10..<0.30: 30
        case 0.30..<0.50: 10
        case 0.50..<0.75: -10
        default: -30
        }
    }

    private static func clamp(_ score: Int) -> Int { min(max(score, 300), 850) }

    private static func percent(_ value: Double) -> String {
        value.formatted(.percent.precision(.fractionLength(0)))
    }

    /// Ranked, plain-language recommendations for this profile.
    public static func recommendations(for profile: CreditProfile) -> [String] {
        var items: [String] = []
        if profile.utilization >= 0.30 {
            items.append("Get utilization under 30% — it is the fastest lever you control.")
        } else if profile.utilization >= 0.10 {
            items.append("Push utilization below 10% to reach the top scoring band.")
        }
        if profile.onTimePaymentRate < 1.0 {
            items.append("Set up autopay for minimums so payment history stays perfect.")
        }
        if profile.hardInquiries >= 3 {
            items.append("Hold off on new applications — \(profile.hardInquiries) recent inquiries are weighing on your score.")
        }
        if profile.averageAccountAgeMonths < 36 {
            items.append("Keep older accounts open. Average age is \(profile.averageAgeDescription).")
        }
        if items.isEmpty {
            items.append("Your profile is healthy. Keep balances low and payments on time.")
        }
        return items
    }
}
