import SwiftUI
import FionaKit

struct MoreView: View {
    private struct Destination: Identifiable {
        let id = UUID()
        let title: String
        let symbol: String
        let colorHex: String
        let view: AnyView
    }

    private var sections: [(String, [Destination])] {
        [
            ("Money", [
                Destination(title: "Transactions", symbol: "list.bullet.rectangle",
                            colorHex: "8B5CF6", view: AnyView(TransactionsView())),
                Destination(title: "Budget", symbol: "chart.pie.fill",
                            colorHex: "F59E0B", view: AnyView(BudgetView())),
                Destination(title: "Insights", symbol: "sparkles",
                            colorHex: "2563EB", view: AnyView(InsightsView()))
            ]),
            ("Grow", [
                Destination(title: "Investments", symbol: "chart.line.uptrend.xyaxis",
                            colorHex: "10B981", view: AnyView(InvestmentsView())),
                Destination(title: "Credit Center", symbol: "gauge.medium",
                            colorHex: "EC4899", view: AnyView(CreditView())),
                Destination(title: "Debt Planner", symbol: "creditcard.fill",
                            colorHex: "EF4444", view: AnyView(DebtView()))
            ]),
            ("More", [
                Destination(title: "Reports", symbol: "doc.text.fill",
                            colorHex: "059669", view: AnyView(ReportsView())),
                Destination(title: "Perks", symbol: "tag.fill",
                            colorHex: "F97316", view: AnyView(PerksView())),
                Destination(title: "Notifications", symbol: "bell.fill",
                            colorHex: "0EA5E9", view: AnyView(NotificationsView())),
                Destination(title: "Premium", symbol: "crown.fill",
                            colorHex: "A855F7", view: AnyView(PremiumView())),
                Destination(title: "Profile", symbol: "person.fill",
                            colorHex: "64748B", view: AnyView(ProfileView()))
            ])
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ForEach(sections, id: \.0) { title, items in
                    VStack(spacing: 10) {
                        SectionHeader(title)
                        VStack(spacing: 0) {
                            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                                NavigationLink(destination: item.view) {
                                    HStack(spacing: 12) {
                                        IconBadge(systemName: item.symbol,
                                                  color: Color(hex: item.colorHex), size: 36)
                                        Text(item.title)
                                            .font(.system(size: 15))
                                            .foregroundStyle(Theme.textPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(Theme.textTertiary)
                                    }
                                    .padding(.vertical, 11)
                                }
                                .buttonStyle(.plain)
                                if index < items.count - 1 {
                                    Divider().padding(.leading, 48)
                                }
                            }
                        }
                        .cardStyle(padding: 14)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .screenBackground()
        .navigationTitle("More")
        .navigationBarTitleDisplayMode(.inline)
    }
}
