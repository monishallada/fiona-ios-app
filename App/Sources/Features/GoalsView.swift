import SwiftUI
import FionaKit

struct GoalsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var state: LoadState<[Goal]> = .idle

    var body: some View {
        ScrollView {
            switch state {
            case .idle, .loading:
                ProgressView().padding(.top, 80)
            case .failed(let message):
                ErrorStateView(message: message) { Task { await load() } }
            case .loaded(let goals):
                content(goals)
            }
        }
        .screenBackground()
        .navigationTitle("Goals")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    @ViewBuilder
    private func content(_ goals: [Goal]) -> some View {
        if goals.isEmpty {
            EmptyStateView(symbol: "target", title: "No goals yet",
                           message: "Create a savings goal to start tracking progress.")
        } else {
            VStack(spacing: 14) {
                summary(goals)
                SectionHeader("Your Goals")
                ForEach(goals) { goal in
                    GoalCard(goal: goal)
                }
                advisorNudge
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    private func summary(_ goals: [Goal]) -> some View {
        let saved = Money.sum(goals.map(\.current))
        let target = Money.sum(goals.map(\.target))
        return VStack(alignment: .leading, spacing: 8) {
            Text("Total Saved")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            Text(saved.formatted)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("of \(target.formatted) across \(goals.count) goals")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textTertiary)
            ProgressTrack(progress: saved.fraction(of: target), color: Theme.primary)
                .padding(.top, 4)
        }
        .cardStyle(padding: 18)
    }

    private var advisorNudge: some View {
        HStack(spacing: 12) {
            MascotView(size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text("Achieve more with FIONA")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text("I'll help you stay on track and reach your goals faster.")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .cardStyle()
    }

    private func load() async {
        state = .loading
        do {
            state = .loaded(try await environment.goals.goals())
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

struct GoalCard: View {
    var goal: Goal

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                IconBadge(systemName: goal.symbolName, color: Color(hex: goal.colorHex), size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("\(goal.current.formatted) / \(goal.target.formatted)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Text("\(goal.percentComplete)%")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(hex: goal.colorHex))
            }

            ProgressTrack(progress: goal.progress, color: Color(hex: goal.colorHex))

            HStack {
                Text("\(goal.monthlyContribution.formatted)/mo")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
                // A goal with no contribution has no completion date, and
                // inventing one would promise something the plan can't deliver.
                if let date = goal.estimatedCompletion() {
                    Text("Est. \(date.formatted(.dateTime.month(.abbreviated).year()))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                } else {
                    Text("No contribution set")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.warning)
                }
            }
        }
        .cardStyle()
    }
}
