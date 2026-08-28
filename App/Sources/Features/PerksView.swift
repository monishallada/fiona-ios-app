import SwiftUI
import FionaKit

struct PerksView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var perks: [Perk] = []
    @State private var category: PerkCategory?

    private var filtered: [Perk] {
        guard let category else { return perks }
        return perks.filter { $0.category == category }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                savingsBanner
                categoryStrip

                if filtered.isEmpty {
                    EmptyStateView(symbol: "tag", title: "No perks here yet",
                                   message: "Try another category.")
                } else {
                    let featured = filtered.filter(\.isFeatured)
                    if !featured.isEmpty && category == nil {
                        SectionHeader("Featured")
                        ForEach(featured) { perk in PerkCard(perk: perk) }
                        SectionHeader("All Perks")
                        ForEach(filtered.filter { !$0.isFeatured }) { perk in PerkCard(perk: perk) }
                    } else {
                        ForEach(filtered) { perk in PerkCard(perk: perk) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle("Perks")
        .navigationBarTitleDisplayMode(.inline)
        .task { perks = (try? await environment.perks.perks()) ?? [] }
    }

    private var savingsBanner: some View {
        let total = Money.sum(perks.compactMap(\.estimatedAnnualSavings))
        return VStack(alignment: .leading, spacing: 6) {
            Text("Available Savings")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.85))
            Text("\(total.formattedWhole)/year")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
            Text("Across \(perks.count) partner offers")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Theme.primary, Theme.primaryDark],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
    }

    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", isSelected: category == nil) { category = nil }
                ForEach(PerkCategory.allCases) { option in
                    chip(title: "\(option.emoji) \(option.displayName)",
                         isSelected: category == option) { category = option }
                }
            }
        }
    }

    private func chip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected ? .white : Theme.textSecondary)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.primary : Theme.surface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct PerkCard: View {
    var perk: Perk
    @State private var isRedeemed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(hex: perk.brandHex))
                    Text(perk.company.prefix(1))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(perk.company)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(perk.category.displayName)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
                Spacer()
            }

            Text(perk.offer)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.primary)

            Text(perk.details)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            if let savings = perk.estimatedAnnualSavings {
                Text("Save about \(savings.formattedWhole)/year")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.positive)
            }

            Button {
                isRedeemed = true
            } label: {
                Text(isRedeemed ? "Redeemed" : "Redeem")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isRedeemed ? Theme.textTertiary : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(isRedeemed ? Theme.surfaceAlt : Theme.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(isRedeemed)

            Text("Terms and conditions apply. Offer provided by \(perk.company).")
                .font(.system(size: 10))
                .foregroundStyle(Theme.textTertiary)
        }
        .cardStyle()
    }
}
