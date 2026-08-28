import SwiftUI
import FionaKit

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var state: LoadState<HomeData> = .idle

    struct HomeData {
        var accounts: [Account]
        var netWorth: NetWorthBreakdown
        var history: [PricePoint]
        var insights: [Insight]
        var cashFlow: CashFlowProjection
        var transactions: [FinancialTransaction]
        var monthlySpend: Money
        var monthlyIncome: Money
    }

    func load(_ environment: AppEnvironment) async {
        state = .loading
        do {
            async let accounts = environment.accounts.accounts()
            async let history = environment.accounts.netWorthHistory(range: .threeMonths)
            async let insights = environment.insights.insights()
            async let bills = environment.accounts.upcomingBills()
            async let transactions = environment.transactions.transactions(limit: nil)

            let loadedAccounts = try await accounts
            let loadedTransactions = try await transactions

            state = .loaded(
                HomeData(
                    accounts: loadedAccounts,
                    netWorth: NetWorthCalculator.breakdown(for: loadedAccounts),
                    history: try await history,
                    insights: try await insights,
                    cashFlow: CashFlowProjector.project(
                        accounts: loadedAccounts,
                        bills: try await bills,
                        expectedIncome: MockData.expectedIncome,
                        through: Date().addingTimeInterval(86400 * 30)
                    ),
                    transactions: loadedTransactions,
                    monthlySpend: BudgetEngine.totalSpend(loadedTransactions),
                    monthlyIncome: BudgetEngine.totalIncome(loadedTransactions)
                )
            )
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

struct HomeView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @StateObject private var model = HomeViewModel()

    var body: some View {
        ScrollView {
            switch model.state {
            case .idle, .loading:
                ProgressView().padding(.top, 80)
            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await model.load(environment) }
                }
            case .loaded(let data):
                content(data)
            }
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }
            ToolbarItem(placement: .principal) {
                Text("F I O N A")
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(Theme.primary)
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(destination: NotificationsView()) {
                    Image(systemName: "bell")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .task { await model.load(environment) }
    }

    @ViewBuilder
    private func content(_ data: HomeViewModel.HomeData) -> some View {
        VStack(spacing: 14) {
            greeting
            netWorthCard(data)
            statPair(data)
            accountsSection(data)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Hi, Omar 👋")
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("Good morning! Here's your\nfinancial overview.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private func netWorthCard(_ data: HomeViewModel.HomeData) -> some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Net Worth")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
                Text(data.netWorth.netWorth.formattedWhole)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                DeltaLabel(percent: 8.7, caption: "vs last month")
                Sparkline(points: data.history, color: Theme.primary)
                    .frame(height: 56)
                    .padding(.top, 10)
            }
            .cardStyle(padding: 16)

            // The mascot peeks out of the card's top-right, as in the mockup.
            MascotView(size: 68, showsBackground: false)
                .offset(x: 2, y: -30)
        }
        .padding(.top, 22)
    }

    private func statPair(_ data: HomeViewModel.HomeData) -> some View {
        let cashFlow = data.monthlyIncome - data.monthlySpend
        return HStack(spacing: 12) {
            statCard(title: "Cash Flow",
                     value: cashFlow.formattedSigned,
                     valueColor: Theme.tint(for: cashFlow),
                     caption: "This month",
                     percent: nil)
            statCard(title: "Savings Rate",
                     value: savingsRate(data),
                     valueColor: Theme.textPrimary,
                     caption: nil,
                     percent: 5.0)
        }
    }

    private func savingsRate(_ data: HomeViewModel.HomeData) -> String {
        guard data.monthlyIncome.amount > 0 else { return "—" }
        let saved = data.monthlyIncome - data.monthlySpend
        let rate = saved.doubleValue / data.monthlyIncome.doubleValue
        return max(rate, 0).formatted(.percent.precision(.fractionLength(0)))
    }

    private func statCard(title: String, value: String, valueColor: Color,
                          caption: String?, percent: Double?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(valueColor)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            if let percent {
                DeltaLabel(percent: percent, caption: "vs last month")
            } else if let caption {
                Text(caption)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .cardStyle(padding: 14)
    }

    private func accountsSection(_ data: HomeViewModel.HomeData) -> some View {
        VStack(spacing: 10) {
            SectionHeader(title: "Accounts") {
                NavigationLink("View all", destination: AccountsView())
                    .font(.system(size: 13, weight: .medium))
            }
            VStack(spacing: 0) {
                ForEach(Array(data.accounts.prefix(3).enumerated()), id: \.element.id) { index, account in
                    AccountRow(account: account)
                    if index < 2 { Divider().padding(.leading, 46) }
                }
            }
            .cardStyle(padding: 14)
        }
    }
}

struct AccountRow: View {
    var account: Account

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle().fill(Color(hex: account.brandHex))
                Image(systemName: account.type.symbolName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 1) {
                Text(account.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(account.maskedNumber)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer()
            Text(account.balance.formatted)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(account.isAsset ? Theme.textPrimary : Theme.negative)
        }
        .padding(.vertical, 9)
    }
}

struct InsightCard: View {
    var insight: Insight

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemName: insight.kind.symbolName,
                      color: Color(hex: insight.kind.colorHex), size: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(insight.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(insight.body)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let impact = insight.estimatedImpact {
                    Text("Est. impact \(impact.formatted)/yr")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.positive)
                        .padding(.top, 2)
                }
            }
        }
        .cardStyle()
    }
}
