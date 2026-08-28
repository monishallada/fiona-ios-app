import SwiftUI
import FionaKit

struct ReportsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var accounts: [Account] = []
    @State private var transactions: [FinancialTransaction] = []
    @State private var budget: Budget?
    @State private var profile: CreditProfile?
    @State private var goals: [Goal] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerCard
                if !accounts.isEmpty { summarySection }
                if let budget { budgetSection(budget) }
                if !goals.isEmpty { goalsSection }
                if let profile { creditSection(profile) }
                exportNote
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Monthly Report")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(Date().formatted(.dateTime.month(.wide).year()))
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Theme.primary, Theme.primaryDark],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    private var summarySection: some View {
        let breakdown = NetWorthCalculator.breakdown(for: accounts)
        let income = BudgetEngine.totalIncome(transactions)
        let spend = BudgetEngine.totalSpend(transactions)
        return VStack(alignment: .leading, spacing: 0) {
            reportTitle("Financial Summary")
            reportRow("Income", income.formatted, Theme.positive)
            Divider()
            reportRow("Spending", spend.formatted, Theme.textPrimary)
            Divider()
            reportRow("Net Savings", (income - spend).formattedSigned,
                      Theme.tint(for: income - spend))
            Divider()
            reportRow("Assets", breakdown.assets.formatted, Theme.textPrimary)
            Divider()
            reportRow("Liabilities", breakdown.liabilities.formatted, Theme.negative)
            Divider()
            reportRow("Net Worth", breakdown.netWorth.formatted, Theme.textPrimary)
        }
        .cardStyle(padding: 0)
    }

    private func budgetSection(_ budget: Budget) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            reportTitle("Budget Performance")
            reportRow("Method", budget.method.displayName, Theme.textPrimary)
            Divider()
            reportRow("Budgeted", budget.totalBudgeted.formatted, Theme.textPrimary)
            Divider()
            reportRow("Spent", budget.totalSpent.formatted, Theme.textPrimary)
            Divider()
            reportRow("Remaining", budget.remaining.formatted,
                      budget.remaining.amount >= 0 ? Theme.positive : Theme.negative)
        }
        .cardStyle(padding: 0)
    }

    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            reportTitle("Goal Progress")
            ForEach(Array(goals.enumerated()), id: \.element.id) { index, goal in
                reportRow(goal.name, "\(goal.percentComplete)%", Color(hex: goal.colorHex))
                if index < goals.count - 1 { Divider() }
            }
        }
        .cardStyle(padding: 0)
    }

    private func creditSection(_ profile: CreditProfile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            reportTitle("Credit Summary")
            reportRow("Score", "\(profile.score)", Color(hex: profile.band.colorHex))
            Divider()
            reportRow("Rating", profile.band.displayName, Theme.textPrimary)
            Divider()
            reportRow("Utilization",
                      profile.utilization.formatted(.percent.precision(.fractionLength(0))),
                      Theme.textPrimary)
        }
        .cardStyle(padding: 0)
    }

    private var exportNote: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.badge.arrow.up")
                .font(.system(size: 22))
                .foregroundStyle(Theme.textTertiary)
            Text("PDF export arrives with the reporting backend.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
    }

    private func reportTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Theme.textTertiary)
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 4)
    }

    private func reportRow(_ label: String, _ value: String, _ color: Color) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func load() async {
        accounts = (try? await environment.accounts.accounts()) ?? []
        transactions = (try? await environment.transactions.transactions(limit: nil)) ?? []
        budget = try? await environment.budgets.budget()
        profile = try? await environment.credit.profile()
        goals = (try? await environment.goals.goals()) ?? []
    }
}
