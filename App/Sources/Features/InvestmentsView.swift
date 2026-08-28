import SwiftUI
import FionaKit
import Charts

struct InvestmentsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var holdings: [Holding] = []
    @State private var performance: [PricePoint] = []
    @State private var watchlist: [Holding] = []
    @State private var range: ChartRange = .month
    @State private var isLoading = true

    var body: some View {
        ScrollView {
            if isLoading {
                ProgressView().padding(.top, 80)
            } else if holdings.isEmpty {
                EmptyStateView(symbol: "chart.line.uptrend.xyaxis",
                               title: "No holdings",
                               message: "Connect a brokerage account to see your portfolio.")
            } else {
                VStack(spacing: 16) {
                    portfolioCard
                    performanceChart
                    analyticsCard
                    allocationCard
                    sectorCard
                    holdingsSection
                    watchlistSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .screenBackground()
        .navigationTitle("Investments")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .onChange(of: range) { Task { await loadPerformance() } }
    }

    private var portfolioCard: some View {
        let value = PortfolioAnalytics.totalValue(holdings)
        let dayGain = PortfolioAnalytics.dayGain(holdings)
        let totalGain = PortfolioAnalytics.totalGain(holdings)
        return VStack(alignment: .leading, spacing: 8) {
            Text("Portfolio Value")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            Text(value.formatted)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 18) {
                gainLabel("Today", dayGain)
                gainLabel("Total", totalGain)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Return")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textTertiary)
                    Text(PortfolioAnalytics.totalReturnPercent(holdings)
                        .formatted(.number.precision(.fractionLength(2))) + "%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.positive)
                }
            }
        }
        .cardStyle(padding: 18)
    }

    private func gainLabel(_ title: String, _ amount: Money) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
            Text(amount.formattedSigned)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.tint(for: amount))
        }
    }

    private var performanceChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            PillPicker(items: ChartRange.allCases, label: { $0.rawValue }, selection: $range)
            Chart(performance) { point in
                LineMark(x: .value("Date", point.date), y: .value("Value", point.value.doubleValue))
                    .foregroundStyle(Theme.positive)
                    .interpolationMethod(.catmullRom)
                AreaMark(x: .value("Date", point.date), y: .value("Value", point.value.doubleValue))
                    .foregroundStyle(
                        LinearGradient(colors: [Theme.positive.opacity(0.2), .clear],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .interpolationMethod(.catmullRom)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine().foregroundStyle(Theme.separator)
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(Money(Decimal(amount)).formattedCompact).font(.system(size: 10))
                        }
                    }
                }
            }
            .frame(height: 180)
        }
        .cardStyle(padding: 18)
    }

    private var analyticsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Analytics")
                .font(.system(size: 15, weight: .semibold))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                metric("Total Return",
                       PortfolioAnalytics.totalReturnPercent(holdings)
                        .formatted(.number.precision(.fractionLength(2))) + "%")
                metric("Annualized",
                       PortfolioAnalytics.annualizedReturn(holdings, overMonths: 18)
                        .map { $0.formatted(.number.precision(.fractionLength(2))) + "%" } ?? "—")
                metric("Dividend Yield",
                       PortfolioAnalytics.dividendYield(holdings)
                        .formatted(.number.precision(.fractionLength(2))) + "%")
                metric("Est. Dividends",
                       PortfolioAnalytics.estimatedAnnualDividends(holdings).formatted)
                metric("Volatility",
                       PortfolioAnalytics.volatility(performance)
                        .formatted(.number.precision(.fractionLength(1))) + "%")
                metric("Diversification",
                       "\(PortfolioAnalytics.diversificationScore(holdings))/100")
            }
            HStack {
                Text("Risk Level")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                let risk = PortfolioAnalytics.riskLevel(holdings)
                Text(risk.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(hex: risk.colorHex))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(hex: risk.colorHex).opacity(0.14))
                    .clipShape(Capsule())
            }
        }
        .cardStyle(padding: 18)
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var allocationCard: some View {
        allocationSection("Allocation", PortfolioAnalytics.allocationByAssetClass(holdings))
    }

    private var sectorCard: some View {
        allocationSection("Sector Breakdown", PortfolioAnalytics.allocationBySector(holdings))
    }

    private func allocationSection(_ title: String, _ slices: [AllocationSlice]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
            Chart(slices) { slice in
                SectorMark(
                    angle: .value("Value", slice.value.doubleValue),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(Color(hex: slice.colorHex))
            }
            .frame(height: 160)

            ForEach(slices) { slice in
                HStack(spacing: 8) {
                    Circle().fill(Color(hex: slice.colorHex)).frame(width: 9, height: 9)
                    Text(slice.label)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Text(slice.value.formatted)
                        .font(.system(size: 13, weight: .semibold))
                    Text(slice.percent.formatted(.number.precision(.fractionLength(0))) + "%")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(width: 38, alignment: .trailing)
                }
            }
        }
        .cardStyle(padding: 18)
    }

    private var holdingsSection: some View {
        VStack(spacing: 12) {
            SectionHeader("Holdings")
            VStack(spacing: 0) {
                ForEach(Array(holdings.enumerated()), id: \.element.id) { index, holding in
                    HoldingRow(holding: holding)
                    if index < holdings.count - 1 { Divider() }
                }
            }
            .cardStyle(padding: 12)
        }
    }

    @ViewBuilder
    private var watchlistSection: some View {
        if !watchlist.isEmpty {
            VStack(spacing: 12) {
                SectionHeader("Watchlist")
                VStack(spacing: 0) {
                    ForEach(Array(watchlist.enumerated()), id: \.element.id) { index, holding in
                        WatchlistRow(holding: holding)
                        if index < watchlist.count - 1 { Divider() }
                    }
                }
                .cardStyle(padding: 12)
            }
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        holdings = (try? await environment.investments.holdings()) ?? []
        watchlist = (try? await environment.investments.watchlist()) ?? []
        await loadPerformance()
    }

    private func loadPerformance() async {
        performance = (try? await environment.investments.performance(range: range)) ?? []
    }
}

struct HoldingRow: View {
    var holding: Holding

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color(hex: holding.assetClass.colorHex).opacity(0.14))
                Text(holding.symbol.prefix(4))
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(hex: holding.assetClass.colorHex))
            }
            .frame(width: 44, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(holding.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text("\(holding.shares.formatted(.number.precision(.fractionLength(0...2)))) shares · \(holding.currentPrice.formatted)")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(holding.marketValue.formatted)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(holding.totalReturnPercent.formatted(.number.precision(.fractionLength(1))) + "%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.tint(forPercent: holding.totalReturnPercent))
            }
        }
        .padding(.vertical, 10)
    }
}

struct WatchlistRow: View {
    var holding: Holding

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(holding.symbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(holding.name)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(holding.currentPrice.formatted)
                    .font(.system(size: 14, weight: .semibold))
                Text(holding.dayReturnPercent.formatted(.number.precision(.fractionLength(2))) + "%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.tint(forPercent: holding.dayReturnPercent))
            }
        }
        .padding(.vertical, 10)
    }
}
