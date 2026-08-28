import SwiftUI
import FionaKit

struct CreditView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var profile: CreditProfile?
    @State private var simulation: CreditSimulation?
    @State private var selectedAction: CreditAction?

    private var actions: [CreditAction] {
        [
            .payDownRevolving(Money(1000)),
            .payDownRevolving(Money(2800)),
            .openNewCard(limit: Money(5000)),
            .closeOldestCard,
            .hardInquiry,
            .missPayment
        ]
    }

    var body: some View {
        ScrollView {
            if let profile {
                VStack(spacing: 16) {
                    scoreCard(profile)
                    factorsCard(profile)
                    simulatorCard(profile)
                    recommendationsCard(profile)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            } else {
                ProgressView().padding(.top, 80)
            }
        }
        .screenBackground()
        .navigationTitle("Credit Center")
        .navigationBarTitleDisplayMode(.inline)
        .task { profile = try? await environment.credit.profile() }
    }

    private func scoreCard(_ profile: CreditProfile) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .trim(from: 0, to: 0.75)
                    .stroke(Theme.separator, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(135))
                Circle()
                    .trim(from: 0, to: 0.75 * scoreFraction(profile.score))
                    .stroke(Color(hex: profile.band.colorHex),
                            style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(135))
                VStack(spacing: 2) {
                    Text("\(profile.score)")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(profile.band.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(hex: profile.band.colorHex))
                }
            }
            .frame(width: 190, height: 190)

            HStack(spacing: 5) {
                Image(systemName: profile.scoreChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 11, weight: .bold))
                Text("\(abs(profile.scoreChange)) points since last month")
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(Theme.tint(forPercent: Double(profile.scoreChange)))
        }
        .cardStyle(padding: 20)
    }

    private func scoreFraction(_ score: Int) -> Double {
        // FICO runs 300–850, so the gauge maps that range, not 0–850.
        min(max(Double(score - 300) / 550, 0), 1)
    }

    private func factorsCard(_ profile: CreditProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Score Factors")
                .font(.system(size: 15, weight: .semibold))
            factorRow("Credit Utilization",
                      profile.utilization.formatted(.percent.precision(.fractionLength(0))),
                      profile.utilization < 0.30 ? Theme.positive : Theme.warning)
            Divider()
            factorRow("Payment History",
                      profile.onTimePaymentRate.formatted(.percent.precision(.fractionLength(0))),
                      profile.onTimePaymentRate >= 0.99 ? Theme.positive : Theme.negative)
            Divider()
            factorRow("Average Account Age", profile.averageAgeDescription, Theme.textPrimary)
            Divider()
            factorRow("Open Accounts", "\(profile.openAccounts)", Theme.textPrimary)
            Divider()
            factorRow("Hard Inquiries", "\(profile.hardInquiries)",
                      profile.hardInquiries <= 2 ? Theme.positive : Theme.warning)
        }
        .cardStyle(padding: 18)
    }

    private func factorRow(_ title: String, _ value: String, _ color: Color) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(color)
        }
    }

    private func simulatorCard(_ profile: CreditProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Credit Simulator")
                .font(.system(size: 15, weight: .semibold))
            Text("See how a decision might move your score.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)

            ForEach(actions) { action in
                Button {
                    selectedAction = action
                    simulation = CreditSimulator.simulate(profile: profile, action: action)
                } label: {
                    HStack {
                        Text(action.title)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
                if action.id != actions.last?.id { Divider() }
            }

            if let simulation {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(simulation.projectedScore)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(simulation.delta >= 0 ? "+\(simulation.delta)" : "\(simulation.delta)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.tint(forPercent: Double(simulation.delta)))
                    }
                    Text(simulation.explanation)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Estimate only. Scoring models are proprietary and results vary.")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.top, 2)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.surfaceAlt)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .cardStyle(padding: 18)
    }

    private func recommendationsCard(_ profile: CreditProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recommendations")
                .font(.system(size: 15, weight: .semibold))
            ForEach(CreditSimulator.recommendations(for: profile), id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.primary)
                        .padding(.top, 2)
                    Text(item)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .cardStyle(padding: 18)
    }
}
