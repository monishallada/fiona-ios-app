import SwiftUI
import FionaKit

enum Tab: Hashable, CaseIterable {
    case home, accounts, ask, goals, more

    var title: String {
        switch self {
        case .home: "Home"
        case .accounts: "Accounts"
        case .ask: "Ask FIONA"
        case .goals: "Goals"
        case .more: "More"
        }
    }

    /// Opens straight to a tab when launched with `-initialTab <name>`,
    /// so UI tests and screenshot runs can target one screen.
    static var launchArgumentTab: Tab? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-initialTab"),
              index + 1 < arguments.count else { return nil }
        switch arguments[index + 1] {
        case "home": return .home
        case "accounts": return .accounts
        case "ask": return .ask
        case "goals": return .goals
        case "more": return .more
        default: return nil
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .accounts: "creditcard.fill"
        case .ask: "plus"
        case .goals: "target"
        case .more: "square.grid.2x2.fill"
        }
    }
}

struct MainTabView: View {
    @State private var selection: Tab = Tab.launchArgumentTab ?? .home

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selection {
                case .home: NavigationStack { HomeView() }
                case .accounts: NavigationStack { AccountsView() }
                case .ask: NavigationStack { ChatView() }
                case .goals: NavigationStack { GoalsView() }
                case .more: NavigationStack { MoreView() }
                }
            }
            .frame(maxHeight: .infinity)

            FionaTabBar(selection: $selection)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

/// Custom bar matching the mockups: five items with the centre "Ask FIONA"
/// action raised into a filled blue circle above the bar.
struct FionaTabBar: View {
    @Binding var selection: Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                if tab == .ask {
                    askButton
                } else {
                    item(tab)
                }
            }
        }
        .padding(.top, 8)
        .background(
            Theme.surface
                .shadow(color: .black.opacity(0.06), radius: 10, y: -3)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func item(_ tab: Tab) -> some View {
        Button {
            selection = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 18, weight: .medium))
                Text(tab.title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selection == tab ? Theme.primary : Theme.textTertiary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private var askButton: some View {
        Button {
            selection = .ask
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(Theme.primary)
                        .shadow(color: Theme.primary.opacity(0.4), radius: 8, y: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 46, height: 46)
                .offset(y: -14)

                Text("Ask FIONA")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(selection == .ask ? Theme.primary : Theme.textTertiary)
                    .offset(y: -12)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
