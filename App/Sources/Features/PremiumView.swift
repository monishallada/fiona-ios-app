import SwiftUI
import FionaKit

struct PremiumView: View {
    private let freeFeatures = [
        "AI Chat (limited)", "Budgeting", "Spending Tracking",
        "Goal Tracking", "Basic Reports", "Connected Accounts"
    ]

    private let premiumFeatures = [
        "Unlimited AI Conversations", "Advanced Investment Analytics",
        "Personalized Financial Plans", "AI Portfolio Analysis",
        "Priority Support", "Advanced Reports"
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 10) {
                    MascotView(size: 84)
                    Text("FIONA Premium")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Unlimited access to your AI financial advisor.")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 12)

                planCard(title: "Free", price: "$0", features: freeFeatures,
                         highlighted: false, badge: "Current plan")
                planCard(title: "Premium", price: "$9.99/mo", features: premiumFeatures,
                         highlighted: true, badge: nil)

                Text("Subscriptions are handled by the billing backend and are not active in this build.")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle("Premium")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func planCard(title: String, price: String, features: [String],
                          highlighted: Bool, badge: String?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(highlighted ? .white : Theme.textPrimary)
                Spacer()
                if let badge {
                    Text(badge)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Theme.surfaceAlt)
                        .clipShape(Capsule())
                }
            }
            Text(price)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(highlighted ? .white : Theme.textPrimary)

            ForEach(features, id: \.self) { feature in
                HStack(spacing: 9) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(highlighted ? .white : Theme.primary)
                    Text(feature)
                        .font(.system(size: 14))
                        .foregroundStyle(highlighted ? .white.opacity(0.95) : Theme.textSecondary)
                }
            }

            if highlighted {
                Text("Upgrade")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.top, 4)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Group {
                if highlighted {
                    LinearGradient(colors: [Theme.primary, Theme.primaryDark],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                } else {
                    Theme.surface
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }
}
