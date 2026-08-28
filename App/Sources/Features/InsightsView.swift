import SwiftUI
import FionaKit
import Charts

struct InsightsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var insights: [Insight] = []
    @State private var trend: [PricePoint] = []
    @State private var spendByCategory: [(TransactionCategory, Money)] = []
    @State private var isLoading = true

    var body: some View {
        ScrollView {
            if isLoading {
                ProgressView().padding(.top, 80)
            } else {
                VStack(spacing: 14) {
                    trendCard
                    periodPill
                    categoryCard
                    opportunityCard
                    breakdownCard
                    SectionHeader("All Insights")
                    ForEach(insights) { insight in
                        InsightCard(insight: insight)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .screenBackground()
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private var periodPill: some View {
        HStack {
            HStack(spacing: 5) {
                Text("This Month")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Spacer()
        }
    }

    private var trendCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Spending Trend")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Text("You spent 12% less on dining out this month. Great job!")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Chart(trend) { point in
                LineMark(x: .value("Date", point.date), y: .value("Spend", point.value.doubleValue))
                    .foregroundStyle(Theme.primary)
                    .interpolationMethod(.catmullRom)
                AreaMark(x: .value("Date", point.date), y: .value("Spend", point.value.doubleValue))
                    .foregroundStyle(
                        LinearGradient(colors: [Theme.primary.opacity(0.22), .clear],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .interpolationMethod(.catmullRom)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine().foregroundStyle(Theme.separator)
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(Money(Decimal(amount)).formattedCompact)
                                .font(.system(size: 10))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine().foregroundStyle(Theme.separator.opacity(0.5))
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.system(size: 10))
                }
            }
            .frame(height: 170)
        }
        .cardStyle(padding: 18)
    }

    private var categoryCard: some View {
        let total = Money.sum(spendByCategory.map(\.1))
        return Group {
            if let top = spendByCategory.first {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Top Spending Category")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)

                    HStack(spacing: 11) {
                        ZStack {
                            Circle().fill(Color(hex: top.0.colorHex).opacity(0.15))
                            Image(systemName: top.0.symbolName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Color(hex: top.0.colorHex))
                        }
                        .frame(width: 38, height: 38)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(top.0.displayName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text(top.1.fraction(of: total)
                                .formatted(.percent.precision(.fractionLength(0))) + " of total spending")
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.textTertiary)
                        }
                        Spacer()
                        Text(top.1.formattedWhole)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Theme.textPrimary)
                    }

                    ProgressTrack(progress: top.1.fraction(of: total),
                                  color: Color(hex: top.0.colorHex), height: 6)
                }
                .cardStyle(padding: 16)
            }
        }
    }

    private var breakdownCard: some View {
        let total = Money.sum(spendByCategory.map(\.1))
        return VStack(alignment: .leading, spacing: 12) {
            Text("All Categories")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            ForEach(spendByCategory.prefix(8), id: \.0) { category, amount in
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: category.symbolName)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: category.colorHex))
                            .frame(width: 18)
                        Text(category.displayName)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(amount.formatted)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(amount.fraction(of: total).formatted(.percent.precision(.fractionLength(0))))
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textTertiary)
                            .frame(width: 36, alignment: .trailing)
                    }
                    ProgressTrack(progress: amount.fraction(of: total),
                                  color: Color(hex: category.colorHex), height: 5)
                }
            }
        }
        .cardStyle(padding: 16)
    }

    /// Highlighted opportunity card with its own call to action, as drawn.
    private var opportunityCard: some View {
        Group {
            if let opportunity = insights.first(where: { $0.kind == .opportunity }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(opportunity.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(opportunity.body)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("View Details")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                        .padding(.top, 2)
                }
                .cardStyle(padding: 16)
            }
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        insights = (try? await environment.insights.insights()) ?? []
        trend = (try? await environment.insights.spendingTrend(range: .month)) ?? []
        let transactions = (try? await environment.transactions.transactions(limit: nil)) ?? []
        spendByCategory = BudgetEngine.spendByCategory(transactions)
            .sorted { $0.value > $1.value }
            .map { ($0.key, $0.value) }
    }
}
