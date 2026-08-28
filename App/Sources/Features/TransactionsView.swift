import SwiftUI
import FionaKit

struct TransactionsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var state: LoadState<[FinancialTransaction]> = .idle
    @State private var query = ""
    @State private var categoryFilter: TransactionCategory?

    var body: some View {
        VStack(spacing: 0) {
            searchAndFilter

            ScrollView {
                switch state {
                case .idle, .loading:
                    ProgressView().padding(.top, 80)
                case .failed(let message):
                    ErrorStateView(message: message) { Task { await load() } }
                case .loaded(let transactions):
                    content(filtered(transactions))
                }
            }
        }
        .screenBackground()
        .navigationTitle("Transactions")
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

    private var searchAndFilter: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textTertiary)
                    TextField("Search transactions", text: $query)
                        .font(.system(size: 14))
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 11)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Menu {
                    Button("All Categories") { categoryFilter = nil }
                    Divider()
                    ForEach(TransactionCategory.allCases) { category in
                        Button(category.displayName) { categoryFilter = category }
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(Theme.primary)
                }
            }

            HStack {
                Menu {
                    Text("This Month")
                } label: {
                    HStack(spacing: 5) {
                        Text(categoryFilter?.displayName ?? "This Month")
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
                }
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private func filtered(_ transactions: [FinancialTransaction]) -> [FinancialTransaction] {
        transactions.filter { transaction in
            let matchesQuery = query.isEmpty
                || transaction.merchant.localizedCaseInsensitiveContains(query)
                || transaction.category.displayName.localizedCaseInsensitiveContains(query)
            let matchesCategory = categoryFilter == nil || transaction.category == categoryFilter
            return matchesQuery && matchesCategory
        }
    }

    @ViewBuilder
    private func content(_ transactions: [FinancialTransaction]) -> some View {
        if transactions.isEmpty {
            EmptyStateView(
                symbol: "magnifyingglass",
                title: "No transactions found",
                message: "Try a different search term or clear the category filter."
            )
        } else {
            LazyVStack(alignment: .leading, spacing: 16) {
                ForEach(grouped(transactions), id: \.0) { day, items in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(day.formatted(.dateTime.month(.abbreviated).day().year()))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)

                        VStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.element.id) { index, transaction in
                                FinancialTransactionRow(transaction: transaction)
                                if index < items.count - 1 {
                                    Divider().padding(.leading, 46)
                                }
                            }
                        }
                        .cardStyle(padding: 14)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }

    private func grouped(_ transactions: [FinancialTransaction]) -> [(Date, [FinancialTransaction])] {
        let calendar = Calendar.current
        let buckets = Dictionary(grouping: transactions) { calendar.startOfDay(for: $0.date) }
        return buckets.sorted { $0.key > $1.key }.map { ($0.key, $0.value) }
    }

    private func load() async {
        state = .loading
        do {
            state = .loaded(try await environment.transactions.transactions(limit: nil))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

struct FinancialTransactionRow: View {
    var transaction: FinancialTransaction

    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle().fill(Color(hex: transaction.category.colorHex))
                Image(systemName: transaction.category.symbolName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(transaction.merchant)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if transaction.isRecurring {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
                Text(transaction.category.displayName)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer()
            Text(transaction.amount.formattedSigned)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(transaction.isIncome ? Theme.positive : Theme.textPrimary)
        }
        .padding(.vertical, 9)
    }
}
