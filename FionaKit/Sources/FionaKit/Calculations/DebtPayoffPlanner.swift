import Foundation

public enum DebtPayoffPlanner {
    /// Hard stop on the amortization loop.
    ///
    /// When the monthly payment barely exceeds accruing interest, payoff can take
    /// centuries — or never happen. Simulating is bounded so a pathological input
    /// returns a truthful "not payable" result instead of hanging the UI.
    static let maxMonths = 600

    public static func totalBalance(_ debts: [Debt]) -> Money {
        Money.sum(debts.map(\.balance))
    }

    public static func totalMinimumPayment(_ debts: [Debt]) -> Money {
        Money.sum(debts.map(\.minimumPayment))
    }

    /// Order debts are attacked in, given a strategy.
    public static func order(_ debts: [Debt], by strategy: PayoffStrategy) -> [Debt] {
        switch strategy {
        case .avalanche:
            // Highest rate first minimises total interest.
            debts.sorted { $0.apr > $1.apr }
        case .snowball:
            // Smallest balance first clears accounts soonest.
            debts.sorted { $0.balance < $1.balance }
        case .aiOptimized:
            // Rate weighted by how quickly the balance can be cleared, so a
            // small high-rate debt outranks a large one at a similar rate.
            debts.sorted { lhs, rhs in
                weight(for: lhs) > weight(for: rhs)
            }
        }
    }

    private static func weight(for debt: Debt) -> Double {
        let balance = debt.balance.doubleValue
        guard balance > 0 else { return 0 }
        return debt.apr / max(balance / 1000, 1)
    }

    /// Simulates month-by-month repayment, applying every spare dollar to the
    /// focus debt while the rest receive minimums.
    ///
    /// Returns `nil` when the monthly budget cannot cover the minimum payments —
    /// there is no valid plan to show, and inventing one would mislead.
    public static func plan(
        debts: [Debt],
        monthlyBudget: Money,
        strategy: PayoffStrategy,
        from startDate: Date = Date()
    ) -> PayoffPlan? {
        let active = debts.filter { $0.balance.amount > 0 }
        guard !active.isEmpty else {
            return PayoffPlan(
                strategy: strategy,
                monthsToDebtFree: 0,
                totalInterest: .zero,
                totalPaid: .zero,
                order: [],
                payoffDate: startDate
            )
        }

        let minimums = totalMinimumPayment(active)
        guard monthlyBudget >= minimums else { return nil }

        let ordered = order(active, by: strategy)
        var balances = ordered.map { ($0.id, $0.balance.amount, $0.monthlyRate, $0.minimumPayment.amount) }
        var totalInterest = Decimal.zero
        var totalPaid = Decimal.zero
        var months = 0

        while balances.contains(where: { $0.1 > 0 }) && months < maxMonths {
            months += 1
            var available = monthlyBudget.amount

            // Accrue interest, then pay minimums in strategy order.
            for index in balances.indices where balances[index].1 > 0 {
                let interest = balances[index].1 * balances[index].2
                balances[index].1 += interest
                totalInterest += interest

                let payment = Swift.min(balances[index].3, balances[index].1, available)
                balances[index].1 -= payment
                available -= payment
                totalPaid += payment
            }

            // Everything left over attacks the first unpaid debt in order.
            for index in balances.indices where balances[index].1 > 0 && available > 0 {
                let payment = Swift.min(available, balances[index].1)
                balances[index].1 -= payment
                available -= payment
                totalPaid += payment
            }
        }

        guard months < maxMonths else { return nil }

        let payoffDate = Calendar.current.date(byAdding: .month, value: months, to: startDate)
        return PayoffPlan(
            strategy: strategy,
            monthsToDebtFree: months,
            totalInterest: Money(totalInterest),
            totalPaid: Money(totalPaid),
            order: ordered,
            payoffDate: payoffDate
        )
    }

    /// Interest saved by choosing `strategy` over paying only minimums.
    public static func interestSaved(
        debts: [Debt],
        monthlyBudget: Money,
        strategy: PayoffStrategy
    ) -> Money? {
        guard
            let optimized = plan(debts: debts, monthlyBudget: monthlyBudget, strategy: strategy),
            let baseline = plan(debts: debts, monthlyBudget: totalMinimumPayment(debts), strategy: .snowball)
        else { return nil }
        let saved = baseline.totalInterest - optimized.totalInterest
        return saved.amount > 0 ? saved : .zero
    }
}
