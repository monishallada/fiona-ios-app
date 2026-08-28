import SwiftUI
import FionaKit

struct DebtView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var debts: [Debt] = []
    @State private var strategy: PayoffStrategy = .avalanche
    @State private var monthlyPayment: Double = 900

    private var plan: PayoffPlan? {
        DebtPayoffPlanner.plan(
            debts: debts,
            monthlyBudget: Money(Decimal(monthlyPayment)),
            strategy: strategy
        )
    }

    var body: some View {
        ScrollView {
            if debts.isEmpty {
                EmptyStateView(symbol: "checkmark.seal.fill", title: "No debt",
                               message: "You have no tracked debts. Nicely done.")
            } else {
                VStack(spacing: 16) {
                    summaryCard
                    strategyCard
                    planCard
                    debtsSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .screenBackground()
        .navigationTitle("Debt Planner")
        .navigationBarTitleDisplayMode(.inline)
        .task { debts = (try? await environment.debts.debts()) ?? [] }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Total Debt")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            Text(DebtPayoffPlanner.totalBalance(debts).formatted)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("Minimum payments: \(DebtPayoffPlanner.totalMinimumPayment(debts).formatted)/mo")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textTertiary)
        }
        .cardStyle(padding: 18)
    }

    private var strategyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Strategy")
                .font(.system(size: 15, weight: .semibold))
            Picker("Strategy", selection: $strategy) {
                ForEach(PayoffStrategy.allCases) { option in
                    Text(option.displayName).tag(option)
                }
            }
            .pickerStyle(.segmented)
            Text(strategy.explanation)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Monthly payment")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Text(Money(Decimal(monthlyPayment)).formattedWhole)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.primary)
                }
                Slider(value: $monthlyPayment,
                       in: minimumSlider...2500,
                       step: 25)
            }
            .padding(.top, 4)
        }
        .cardStyle(padding: 18)
    }

    /// The slider cannot go below the required minimums — a payment under them
    /// has no valid plan, so offering it would only produce an error state.
    private var minimumSlider: Double {
        max(DebtPayoffPlanner.totalMinimumPayment(debts).doubleValue, 50)
    }

    @ViewBuilder
    private var planCard: some View {
        if let plan {
            VStack(alignment: .leading, spacing: 12) {
                Text("Your Plan")
                    .font(.system(size: 15, weight: .semibold))
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    planMetric("Debt-free in", "\(plan.monthsToDebtFree) mo")
                    planMetric("Payoff date",
                               plan.payoffDate?.formatted(.dateTime.month(.abbreviated).year()) ?? "—")
                    planMetric("Total interest", plan.totalInterest.formatted)
                    planMetric("Total paid", plan.totalPaid.formatted)
                }
                if let saved = DebtPayoffPlanner.interestSaved(
                    debts: debts,
                    monthlyBudget: Money(Decimal(monthlyPayment)),
                    strategy: strategy
                ), saved.amount > 0 {
                    Text("Saves \(saved.formatted) in interest versus paying minimums only.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.positive)
                }
            }
            .cardStyle(padding: 18)
        } else {
            Text("Increase the monthly payment to at least the sum of your minimums to see a plan.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.warning)
                .cardStyle(padding: 18)
        }
    }

    private func planMetric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var debtsSection: some View {
        VStack(spacing: 12) {
            SectionHeader("Payoff Order")
            VStack(spacing: 0) {
                let ordered = DebtPayoffPlanner.order(debts, by: strategy)
                ForEach(Array(ordered.enumerated()), id: \.element.id) { index, debt in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Theme.primaryLight)
                            Text("\(index + 1)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Theme.primary)
                        }
                        .frame(width: 30, height: 30)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(debt.name)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("\(debt.apr.formatted(.number.precision(.fractionLength(2))))% APR · min \(debt.minimumPayment.formatted)")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textTertiary)
                        }
                        Spacer()
                        Text(debt.balance.formatted)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                    }
                    .padding(.vertical, 11)
                    if index < ordered.count - 1 { Divider() }
                }
            }
            .cardStyle(padding: 12)
        }
    }
}
