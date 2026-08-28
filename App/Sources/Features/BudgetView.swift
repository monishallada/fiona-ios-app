import SwiftUI
import FionaKit

struct BudgetView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var state: LoadState<Budget> = .idle

    var body: some View {
        ScrollView {
            switch state {
            case .idle, .loading:
                ProgressView().padding(.top, 80)
            case .failed(let message):
                ErrorStateView(message: message) { Task { await load() } }
            case .loaded(let budget):
                content(budget)
            }
        }
        .screenBackground()
        .navigationTitle("Budget")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func content(_ budget: Budget) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Monthly Budget")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                HStack(alignment: .firstTextBaseline) {
                    Text("\(budget.remaining.formattedWhole) left of \(budget.totalBudgeted.formattedWhole)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    Spacer()
                    Text("\(100 - budget.percentUsed)%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.positive)
                }
                ProgressTrack(progress: budget.progress, color: Theme.positive, height: 9)
                    .padding(.top, 2)
            }
            .padding(.top, 4)

            methodPicker(budget)

            Text("Categories")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            VStack(spacing: 0) {
                header
                ForEach(Array(budget.lines.enumerated()), id: \.element.id) { index, line in
                    BudgetLineRow(line: line)
                    if index < budget.lines.count - 1 { Divider().padding(.leading, 40) }
                }
            }
            .cardStyle(padding: 14)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var header: some View {
        HStack {
            Spacer()
            Text("Budget").frame(width: 58, alignment: .trailing)
            Text("Spent").frame(width: 58, alignment: .trailing)
            Text("").frame(width: 40, alignment: .trailing)
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(Theme.textTertiary)
        .padding(.bottom, 8)
    }

    private func methodPicker(_ budget: Budget) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Method")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(BudgetMethod.allCases) { method in
                        let isSelected = method == budget.method
                        Button {
                            Task { await select(method) }
                        } label: {
                            Text(method.displayName)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(isSelected ? .white : Theme.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(isSelected ? Theme.primary : Theme.surface)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Text(budget.method.explanation)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private func select(_ method: BudgetMethod) async {
        guard let updated = try? await environment.budgets.setMethod(method) else { return }
        state = .loaded(updated)
    }

    private func load() async {
        state = .loading
        do {
            state = .loaded(try await environment.budgets.budget())
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

struct BudgetLineRow: View {
    var line: BudgetLine

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: line.category.colorHex).opacity(0.15))
                Image(systemName: line.category.symbolName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color(hex: line.category.colorHex))
            }
            .frame(width: 30, height: 30)

            Text(line.category.displayName)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(line.budgeted.formattedWhole)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 58, alignment: .trailing)
            Text(line.spent.formattedWhole)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 58, alignment: .trailing)
            Text("\(line.percentUsed)%")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(percentColor)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(.vertical, 11)
    }

    /// Colour tracks how close the category is to its limit, so an
    /// approaching overspend reads at a glance.
    private var percentColor: Color {
        if line.isOverBudget { return Theme.negative }
        return line.progress >= 0.8 ? Theme.warning : Theme.positive
    }
}
