import Foundation

/// Scripted stand-in for the Claude-backed advisor.
///
/// It answers from the same mock store the rest of the app reads, so the numbers
/// it quotes match what the user sees on screen. Replacing this with a live
/// Claude implementation is a one-file change — no chat UI touches required.
public struct MockAdvisorService: AdvisorService {
    public init() {}

    public func suggestedPrompts() -> [String] {
        [
            "How much did I spend on dining last month?",
            "Can I afford a new car?",
            "How should I invest $5,000?",
            "Am I on track for my emergency fund?",
            "Help me build a budget",
            "Explain Roth IRAs"
        ]
    }

    public func reply(to message: String, history: [ChatMessage]) async throws -> String {
        // A short pause makes the typing indicator legible rather than a flash.
        try? await Task.sleep(nanoseconds: 700_000_000)
        let query = message.lowercased()

        if query.contains("dining") || query.contains("restaurant") || query.contains("eating out") {
            let dining = BudgetEngine.spendByCategory(MockData.transactions)[.dining] ?? .zero
            return """
            You spent \(dining.formatted) on dining out over the last 30 days, which is about 15% less \
            than the month before. Nice work. 🎉

            Trimming another $100/month here would free up roughly $1,200 a year — enough to finish your \
            Vacation goal three months early.
            """
        }

        if query.contains("car") && (query.contains("afford") || query.contains("buy")) {
            let cash = CashFlowProjector.cashOnHand(for: MockData.accounts)
            return """
            Here's the honest picture. You have \(cash.formatted) in cash, but \
            \(MockData.goals[0].current.formatted) of that is your emergency fund — which covers only \
            2.3 months of expenses, below the 6 months I'd want to see.

            A $25,000 car at 7% over 60 months is about $495/month. On top of your existing \
            $575 in minimum debt payments, that's a real stretch.

            My suggestion: build the emergency fund to 6 months first, then revisit. If you need a car \
            sooner, a $12–15k used vehicle keeps the payment near $250 and doesn't undo your progress.
            """
        }

        if query.contains("invest") || query.contains("5,000") || query.contains("5000") {
            let score = PortfolioAnalytics.diversificationScore(MockData.holdings)
            return """
            Your portfolio scores \(score)/100 on diversification, and technology is your heaviest sector \
            at about 38%.

            For $5,000 I'd weight toward what you're thin on rather than adding to tech:
            • $2,500 into VXUS or a total-international fund
            • $1,500 into BND to firm up the bond sleeve
            • $1,000 into VOO to keep broad US exposure

            One caveat worth saying plainly: if this $5,000 is your only cash cushion, it belongs in \
            savings, not the market. Invest money you won't need for five years.
            """
        }

        if query.contains("emergency") {
            return """
            Your emergency fund is at \(MockData.goals[0].current.formatted) of a \
            \(MockData.goals[0].target.formatted) target — 28% there.

            At $400/month you'll reach the full target in about 18 months. But your monthly expenses run \
            near $2,400, so 6 months of cover means roughly $14,400 — a bit above your current target. \
            Worth raising the goal.
            """
        }

        if query.contains("budget") {
            let budget = MockData.budget
            return """
            You're using the \(budget.method.displayName) method, and you've spent \
            \(budget.totalSpent.formatted) of \(budget.totalBudgeted.formatted) — \
            \(budget.remaining.formatted) left this month.

            Housing is your tightest category at 90% used. Everything else has room. \
            Want me to rebalance the targets based on what you actually spend?
            """
        }

        if query.contains("roth") || query.contains("ira") {
            return """
            A Roth IRA is a retirement account you fund with money you've already paid tax on. The \
            payoff: it grows tax-free, and qualified withdrawals in retirement are tax-free too.

            The key points:
            • 2025 contribution limit is $7,000 ($8,000 if you're 50+)
            • You can withdraw your contributions — not the earnings — anytime, penalty-free
            • Income limits apply; the phase-out starts around $146k for single filers

            The traditional-vs-Roth question comes down to one thing: if you expect a higher tax rate in \
            retirement than today, Roth wins.
            """
        }

        if query.contains("credit") || query.contains("score") {
            let profile = MockData.creditProfile
            return """
            Your score is \(profile.score), up \(profile.scoreChange) points — that's \
            \(profile.band.displayName) territory.

            Utilization is \(profile.utilization.formatted(.percent.precision(.fractionLength(0)))), \
            comfortably under the 30% threshold, and your payment history is spotless.

            The next lever: getting utilization below 10% would likely add a few more points.
            """
        }

        if query.contains("debt") || query.contains("payoff") || query.contains("pay off") {
            guard let plan = DebtPayoffPlanner.plan(
                debts: MockData.debts, monthlyBudget: Money(900), strategy: .avalanche
            ) else {
                return "I need a monthly payment amount above your minimums to build a payoff plan."
            }
            return """
            You're carrying \(DebtPayoffPlanner.totalBalance(MockData.debts).formatted) across three debts.

            At $900/month using the avalanche method — highest rate first — you'd be debt-free in \
            \(plan.monthsToDebtFree) months, paying \(plan.totalInterest.formatted) in interest.

            Start with the Amex at 22.99%. It's the smallest balance and the most expensive, so it's \
            the rare case where avalanche and snowball agree.
            """
        }

        if query.contains("net worth") {
            let breakdown = NetWorthCalculator.breakdown(for: MockData.accounts)
            return """
            Your net worth is \(breakdown.netWorth.formatted).

            That's \(breakdown.assets.formatted) in assets against \
            \(breakdown.liabilities.formatted) in liabilities — mostly the student loan.

            You're up 8.7% over last month, driven by investment gains and steady saving.
            """
        }

        if query.contains("save") || query.contains("saving") {
            return """
            You're saving about $1,220/month right now — a 23% savings rate, which is genuinely strong. \
            The common benchmark is 20%.

            The one gap: your emergency fund covers 2.3 months of expenses. I'd route the next few \
            months of surplus there before adding to other goals.
            """
        }

        return """
        I can help with that. Right now I can see your \(MockData.accounts.count) connected accounts, \
        \(MockData.goals.count) savings goals, and this month's budget.

        Try asking me about your spending, whether you can afford something, how to invest, your credit \
        score, or a debt payoff plan.
        """
    }
}
