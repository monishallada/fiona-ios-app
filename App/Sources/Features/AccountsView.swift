import SwiftUI
import FionaKit

struct AccountsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var state: LoadState<[Account]> = .idle

    var body: some View {
        ScrollView {
            switch state {
            case .idle, .loading:
                ProgressView().padding(.top, 80)
            case .failed(let message):
                ErrorStateView(message: message) { Task { await load() } }
            case .loaded(let accounts):
                content(accounts)
            }
        }
        .screenBackground()
        .navigationTitle("Accounts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { Task { await load() } } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.primary)
                }
            }
        }
        .task { await load() }
    }

    private func content(_ accounts: [Account]) -> some View {
        let breakdown = NetWorthCalculator.breakdown(for: accounts)
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Balance")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                Text(breakdown.assets.formatted)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
            }
            .padding(.top, 4)

            Text("All Accounts")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            ForEach(accounts) { account in
                NavigationLink(destination: AccountDetailView(account: account)) {
                    AccountCard(account: account)
                }
                .buttonStyle(.plain)
            }

            NavigationLink(destination: ConnectBankView()) {
                HStack(spacing: 7) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Add Account")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color(hex: "EFF4FF"))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func labeled(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
        }
    }

    private func load() async {
        state = .loading
        do {
            state = .loaded(try await environment.accounts.accounts())
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

/// Full-bleed brand-coloured account card from the mockups.
struct AccountCard: View {
    var account: Account

    var body: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.white.opacity(0.22))
                Image(systemName: account.type.symbolName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(account.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Text(account.maskedNumber)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.78))
            }

            Spacer()

            Text(account.balance.formatted)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(15)
        .background(
            LinearGradient(
                colors: [Color(hex: account.brandHex), Color(hex: account.brandHex).opacity(0.85)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .shadow(color: Color(hex: account.brandHex).opacity(0.25), radius: 8, y: 4)
    }
}

struct AccountDetailView: View {
    @EnvironmentObject private var environment: AppEnvironment
    var account: Account
    @State private var transactions: [FinancialTransaction] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                AccountCard(account: account)

                VStack(spacing: 0) {
                    detailRow("Institution", account.institution)
                    Divider()
                    detailRow("Type", account.type.displayName)
                    Divider()
                    detailRow("Balance", account.balance.formatted)
                    if let available = account.availableBalance {
                        Divider()
                        detailRow("Available", available.formatted)
                    }
                    Divider()
                    detailRow("Status", account.isConnected ? "Connected" : "Disconnected")
                }
                .cardStyle(padding: 0)

                if !transactions.isEmpty {
                    SectionHeader("Recent Transactions")
                    VStack(spacing: 0) {
                        ForEach(Array(transactions.prefix(8).enumerated()), id: \.element.id) { index, transaction in
                            FinancialTransactionRow(transaction: transaction)
                            if index < min(transactions.count, 8) - 1 {
                                Divider().padding(.leading, 52)
                            }
                        }
                    }
                    .cardStyle(padding: 12)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle(account.institution)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            transactions = (try? await environment.transactions.transactions(for: account.id)) ?? []
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}
