import SwiftUI
import FionaKit

struct NotificationsView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @State private var notifications: [AppNotification] = []

    var body: some View {
        ScrollView {
            if notifications.isEmpty {
                EmptyStateView(symbol: "bell.slash", title: "No notifications",
                               message: "You're all caught up.")
            } else {
                VStack(spacing: 10) {
                    ForEach(notifications) { notification in
                        NotificationRow(notification: notification)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .screenBackground()
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Mark all as read") {
                    notifications = notifications.map { item in
                        var updated = item
                        updated.isRead = true
                        return updated
                    }
                }
                .font(.system(size: 13))
            }
        }
        .task { notifications = (try? await environment.notifications.notifications()) ?? [] }
    }
}

struct NotificationRow: View {
    var notification: AppNotification

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemName: notification.kind.symbolName,
                      color: Color(hex: notification.kind.colorHex), size: 38)
            VStack(alignment: .leading, spacing: 3) {
                Text(notification.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(notification.body)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                Text(notification.date, format: .relative(presentation: .numeric))
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
                if !notification.isRead {
                    Circle().fill(Theme.primary).frame(width: 8, height: 8)
                }
            }
        }
        .cardStyle(padding: 14)
    }
}
