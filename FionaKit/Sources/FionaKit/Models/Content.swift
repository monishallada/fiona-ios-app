import Foundation

public enum InsightKind: String, Codable, Sendable {
    case opportunity, warning, achievement, trend

    public var symbolName: String {
        switch self {
        case .opportunity: "lightbulb.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .achievement: "checkmark.seal.fill"
        case .trend: "chart.line.uptrend.xyaxis"
        }
    }

    public var colorHex: String {
        switch self {
        case .opportunity: "2563EB"
        case .warning: "F59E0B"
        case .achievement: "10B981"
        case .trend: "8B5CF6"
        }
    }
}

public struct Insight: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var title: String
    public var body: String
    public var kind: InsightKind
    public var estimatedImpact: Money?

    public init(
        id: UUID = UUID(),
        title: String,
        body: String,
        kind: InsightKind,
        estimatedImpact: Money? = nil
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.kind = kind
        self.estimatedImpact = estimatedImpact
    }
}

public enum PerkCategory: String, Codable, CaseIterable, Sendable, Identifiable {
    case fitness, shopping, dining, travel, technology, education
    case finance, automotive, home, entertainment, local, wellness

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .fitness: "Fitness"
        case .shopping: "Shopping"
        case .dining: "Food & Dining"
        case .travel: "Travel"
        case .technology: "Technology"
        case .education: "Education"
        case .finance: "Finance"
        case .automotive: "Automotive"
        case .home: "Home Services"
        case .entertainment: "Entertainment"
        case .local: "Local"
        case .wellness: "Health & Wellness"
        }
    }

    public var emoji: String {
        switch self {
        case .fitness: "🏋️"
        case .shopping: "🛒"
        case .dining: "🍽"
        case .travel: "✈️"
        case .technology: "💻"
        case .education: "📚"
        case .finance: "💰"
        case .automotive: "🚗"
        case .home: "🏠"
        case .entertainment: "🎬"
        case .local: "☕"
        case .wellness: "❤️"
        }
    }
}

public struct Perk: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var company: String
    public var offer: String
    public var details: String
    public var category: PerkCategory
    public var estimatedAnnualSavings: Money?
    public var expiresAt: Date?
    public var brandHex: String
    public var isFeatured: Bool

    public init(
        id: UUID = UUID(),
        company: String,
        offer: String,
        details: String,
        category: PerkCategory,
        estimatedAnnualSavings: Money? = nil,
        expiresAt: Date? = nil,
        brandHex: String,
        isFeatured: Bool = false
    ) {
        self.id = id
        self.company = company
        self.offer = offer
        self.details = details
        self.category = category
        self.estimatedAnnualSavings = estimatedAnnualSavings
        self.expiresAt = expiresAt
        self.brandHex = brandHex
        self.isFeatured = isFeatured
    }
}

public enum NotificationKind: String, Codable, Sendable {
    case insight, goal, budget, transaction, report, investment, credit, bill

    public var symbolName: String {
        switch self {
        case .insight: "sparkles"
        case .goal: "target"
        case .budget: "chart.pie.fill"
        case .transaction: "creditcard.fill"
        case .report: "doc.text.fill"
        case .investment: "chart.line.uptrend.xyaxis"
        case .credit: "gauge.medium"
        case .bill: "calendar"
        }
    }

    public var colorHex: String {
        switch self {
        case .insight: "2563EB"
        case .goal: "10B981"
        case .budget: "F59E0B"
        case .transaction: "8B5CF6"
        case .report: "059669"
        case .investment: "0EA5E9"
        case .credit: "EC4899"
        case .bill: "EF4444"
        }
    }
}

public struct AppNotification: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var title: String
    public var body: String
    public var kind: NotificationKind
    public var date: Date
    public var isRead: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        body: String,
        kind: NotificationKind,
        date: Date,
        isRead: Bool = false
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.kind = kind
        self.date = date
        self.isRead = isRead
    }
}

public struct UserProfile: Hashable, Codable, Sendable {
    public var fullName: String
    public var email: String
    public var phone: String
    public var currencyCode: String
    public var language: String
    public var isPremium: Bool

    public init(
        fullName: String,
        email: String,
        phone: String,
        currencyCode: String = "USD",
        language: String = "English",
        isPremium: Bool = false
    ) {
        self.fullName = fullName
        self.email = email
        self.phone = phone
        self.currencyCode = currencyCode
        self.language = language
        self.isPremium = isPremium
    }

    public var initials: String {
        fullName.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }
}

public struct ChatMessage: Identifiable, Hashable, Sendable {
    public enum Role: Sendable { case user, assistant }

    public let id: UUID
    public var role: Role
    public var text: String
    public var date: Date

    public init(id: UUID = UUID(), role: Role, text: String, date: Date = Date()) {
        self.id = id
        self.role = role
        self.text = text
        self.date = date
    }
}

public struct Bill: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var amount: Money
    public var dueDate: Date

    public init(id: UUID = UUID(), name: String, amount: Money, dueDate: Date) {
        self.id = id
        self.name = name
        self.amount = amount
        self.dueDate = dueDate
    }
}
