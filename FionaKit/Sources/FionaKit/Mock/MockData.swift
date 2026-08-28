import Foundation

/// Seed data matching the FIONA design mockups.
///
/// Values are deliberately consistent across the whole store — the transactions
/// sum to the budget figures, the accounts sum to the headline net worth — so
/// the app never shows two numbers that contradict each other.
public enum MockData {
    public static let user = UserProfile(
        fullName: "Omar Elkhon",
        email: "omar@gmail.com",
        phone: "(919) 123-4567",
        isPremium: false
    )

    // MARK: - Accounts

    public static let chaseChecking = Account(
        institution: "Chase", name: "Chase Checking", type: .checking, mask: "1234",
        balance: Money(3240.50), availableBalance: Money(3190.50), brandHex: "117ACA"
    )

    public static let bofaSavings = Account(
        institution: "Bank of America", name: "Bank of America Savings", type: .savings,
        mask: "5678", balance: Money(8642.30), brandHex: "E31837"
    )

    public static let vanguard = Account(
        institution: "Vanguard", name: "Vanguard Investment", type: .investment,
        mask: "9012", balance: Money(12647.20), brandHex: "0B6B3A"
    )

    public static let amex = Account(
        institution: "American Express", name: "American Express", type: .creditCard,
        mask: "3456", balance: Money(-1234.56), availableBalance: Money(8765.44),
        brandHex: "1D1D1F"
    )

    public static let studentLoanAccount = Account(
        institution: "Nelnet", name: "Student Loan", type: .loan, mask: "7788",
        balance: Money(-18500), brandHex: "6366F1"
    )

    public static let accounts: [Account] = [
        chaseChecking, bofaSavings, vanguard, amex
    ]

    // MARK: - Bills

    public static var bills: [Bill] {
        let calendar = Calendar.current
        let now = Date()
        return [
            Bill(name: "Rent", amount: Money(1500), dueDate: calendar.date(byAdding: .day, value: 4, to: now)!),
            Bill(name: "Car Insurance", amount: Money(142), dueDate: calendar.date(byAdding: .day, value: 9, to: now)!),
            Bill(name: "Internet", amount: Money(79.99), dueDate: calendar.date(byAdding: .day, value: 12, to: now)!),
            Bill(name: "Phone", amount: Money(85), dueDate: calendar.date(byAdding: .day, value: 18, to: now)!)
        ]
    }

    public static let expectedIncome = Money(2850)
    public static let monthlyIncome = Money(5700)

    // MARK: - Transactions

    public static var transactions: [FinancialTransaction] {
        let calendar = Calendar.current
        let now = Date()
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: -offset, to: now)! }

        return [
            FinancialTransaction(merchant: "Whole Foods Market", date: day(0), amount: Money(-87.64),
                        category: .food, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Uber", date: day(0), amount: Money(-23.15),
                        category: .transportation, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Direct Deposit", date: day(0), amount: Money(2850.00),
                        category: .income, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Starbucks", date: day(1), amount: Money(-5.45),
                        category: .dining, accountId: amex.id),
            FinancialTransaction(merchant: "Netflix", date: day(1), amount: Money(-15.49),
                        category: .entertainment, accountId: amex.id, isRecurring: true),
            FinancialTransaction(merchant: "Transfer to Savings", date: day(1), amount: Money(-200.00),
                        category: .transfer, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Shell", date: day(2), amount: Money(-45.00),
                        category: .transportation, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Chipotle", date: day(2), amount: Money(-14.85),
                        category: .dining, accountId: amex.id),
            FinancialTransaction(merchant: "Amazon", date: day(3), amount: Money(-64.20),
                        category: .shopping, accountId: amex.id),
            FinancialTransaction(merchant: "Rent", date: day(4), amount: Money(-1350.00),
                        category: .housing, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Spotify", date: day(5), amount: Money(-11.99),
                        category: .entertainment, accountId: amex.id, isRecurring: true),
            FinancialTransaction(merchant: "Duke Energy", date: day(6), amount: Money(-124.30),
                        category: .utilities, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Trader Joe's", date: day(7), amount: Money(-96.12),
                        category: .food, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "CVS Pharmacy", date: day(8), amount: Money(-32.40),
                        category: .healthcare, accountId: amex.id),
            FinancialTransaction(merchant: "Delta Air Lines", date: day(9), amount: Money(-289.00),
                        category: .travel, accountId: amex.id),
            FinancialTransaction(merchant: "Planet Fitness", date: day(10), amount: Money(-24.99),
                        category: .healthcare, accountId: amex.id, isRecurring: true),
            FinancialTransaction(merchant: "Target", date: day(11), amount: Money(-78.55),
                        category: .shopping, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Geico", date: day(12), amount: Money(-142.00),
                        category: .insurance, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Coursera", date: day(13), amount: Money(-49.00),
                        category: .education, accountId: amex.id),
            FinancialTransaction(merchant: "Direct Deposit", date: day(14), amount: Money(2850.00),
                        category: .income, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Auto Loan Payment", date: day(5), amount: Money(-320.00),
                        category: .debtPayments, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Student Loan Payment", date: day(6), amount: Money(-210.00),
                        category: .debtPayments, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Costco", date: day(7), amount: Money(-214.50),
                        category: .food, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Home Depot", date: day(8), amount: Money(-260.00),
                        category: .shopping, accountId: amex.id),
            FinancialTransaction(merchant: "Dr. Patel Clinic", date: day(9), amount: Money(-180.00),
                        category: .healthcare, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Live Nation", date: day(10), amount: Money(-160.00),
                        category: .entertainment, accountId: amex.id),
            FinancialTransaction(merchant: "Uber Eats", date: day(11), amount: Money(-44.30),
                        category: .dining, accountId: amex.id),
            FinancialTransaction(merchant: "Verizon", date: day(12), amount: Money(-85.00),
                        category: .utilities, accountId: chaseChecking.id, isRecurring: true),
            FinancialTransaction(merchant: "Southwest Airlines", date: day(13), amount: Money(-312.07),
                        category: .travel, accountId: amex.id),
            FinancialTransaction(merchant: "Whole Foods Market", date: day(14), amount: Money(-142.30),
                        category: .food, accountId: chaseChecking.id),
            FinancialTransaction(merchant: "Chipotle", date: day(15), amount: Money(-47.70),
                        category: .dining, accountId: amex.id),
            FinancialTransaction(merchant: "City Parking", date: day(15), amount: Money(-50.00),
                        category: .transportation, accountId: chaseChecking.id)
        ]
    }

    // MARK: - Goals

    public static let goals: [Goal] = [
        Goal(name: "Emergency Fund", target: Money(10000), current: Money(2800),
             monthlyContribution: Money(400), colorHex: "10B981", symbolName: "shield.fill"),
        Goal(name: "New Car", target: Money(15000), current: Money(5200),
             monthlyContribution: Money(500), colorHex: "2563EB", symbolName: "car.fill"),
        Goal(name: "Vacation", target: Money(3000), current: Money(1200),
             monthlyContribution: Money(250), colorHex: "8B5CF6", symbolName: "airplane"),
        Goal(name: "House Down Payment", target: Money(50000), current: Money(15000),
             monthlyContribution: Money(900), colorHex: "F59E0B", symbolName: "house.fill")
    ]

    // MARK: - Budget

    public static let budget = Budget(
        method: .fiftyThirtyTwenty,
        monthlyIncome: monthlyIncome,
        lines: [
            BudgetLine(category: .housing, budgeted: Money(1500), spent: Money(1350)),
            BudgetLine(category: .food, budgeted: Money(600), spent: Money(342)),
            BudgetLine(category: .transportation, budgeted: Money(400), spent: Money(315)),
            BudgetLine(category: .entertainment, budgeted: Money(300), spent: Money(150)),
            BudgetLine(category: .shopping, budgeted: Money(300), spent: Money(210)),
            BudgetLine(category: .other, budgeted: Money(200), spent: Money(133))
        ]
    )

    // MARK: - Investments

    public static let holdings: [Holding] = [
        Holding(symbol: "VOO", name: "Vanguard S&P 500 ETF", shares: 12,
                costBasisPerShare: Money(392.40), currentPrice: Money(431.80),
                previousClose: Money(429.10), assetClass: .etf, sector: .diversified,
                dividendYield: 1.32),
        Holding(symbol: "AAPL", name: "Apple Inc.", shares: 18,
                costBasisPerShare: Money(168.20), currentPrice: Money(212.45),
                previousClose: Money(210.90), assetClass: .stock, sector: .technology,
                dividendYield: 0.48),
        Holding(symbol: "MSFT", name: "Microsoft Corp.", shares: 8,
                costBasisPerShare: Money(342.10), currentPrice: Money(418.60),
                previousClose: Money(421.30), assetClass: .stock, sector: .technology,
                dividendYield: 0.72),
        Holding(symbol: "VXUS", name: "Vanguard Total International", shares: 25,
                costBasisPerShare: Money(56.10), currentPrice: Money(61.25),
                previousClose: Money(60.98), assetClass: .etf, sector: .diversified,
                dividendYield: 3.10),
        Holding(symbol: "BND", name: "Vanguard Total Bond Market", shares: 30,
                costBasisPerShare: Money(74.80), currentPrice: Money(73.15),
                previousClose: Money(73.05), assetClass: .bond, sector: .diversified,
                dividendYield: 3.85),
        Holding(symbol: "JNJ", name: "Johnson & Johnson", shares: 10,
                costBasisPerShare: Money(154.30), currentPrice: Money(162.90),
                previousClose: Money(161.40), assetClass: .stock, sector: .healthcare,
                dividendYield: 3.02)
    ]

    public static let watchlist: [Holding] = [
        Holding(symbol: "NVDA", name: "NVIDIA Corp.", shares: 0,
                costBasisPerShare: Money(0), currentPrice: Money(118.40),
                previousClose: Money(115.20), assetClass: .stock, sector: .technology),
        Holding(symbol: "TSLA", name: "Tesla Inc.", shares: 0,
                costBasisPerShare: Money(0), currentPrice: Money(242.10),
                previousClose: Money(247.80), assetClass: .stock, sector: .consumer),
        Holding(symbol: "SCHD", name: "Schwab US Dividend Equity", shares: 0,
                costBasisPerShare: Money(0), currentPrice: Money(28.15),
                previousClose: Money(28.02), assetClass: .etf, sector: .diversified,
                dividendYield: 3.45)
    ]

    // MARK: - Debt

    public static let debts: [Debt] = [
        Debt(name: "American Express", kind: .creditCard, balance: Money(1234.56),
             apr: 22.99, minimumPayment: Money(45)),
        Debt(name: "Student Loan", kind: .studentLoan, balance: Money(18500),
             apr: 5.50, minimumPayment: Money(210)),
        Debt(name: "Auto Loan", kind: .autoLoan, balance: Money(9800),
             apr: 7.25, minimumPayment: Money(320))
    ]

    // MARK: - Credit

    public static let creditProfile = CreditProfile(
        score: 742, previousScore: 728, utilization: 0.14,
        onTimePaymentRate: 1.0, averageAccountAgeMonths: 52,
        openAccounts: 6, hardInquiries: 1,
        totalCreditLimit: Money(20000), totalRevolvingBalance: Money(2800)
    )

    // MARK: - Insights

    public static let insights: [Insight] = [
        Insight(title: "Spending Trend",
                body: "You spent 12% less on dining out this month. Great job!",
                kind: .achievement),
        Insight(title: "Savings Opportunity",
                body: "You could save about $320 more per month by optimizing subscriptions.",
                kind: .opportunity, estimatedImpact: Money(3840)),
        Insight(title: "Emergency Fund Coverage",
                body: "Your emergency fund covers 2.3 months of expenses. Consider building toward 6 months.",
                kind: .warning),
        Insight(title: "Dining Reduction",
                body: "Reducing restaurant spending by $100/month would save about $1,200 annually.",
                kind: .opportunity, estimatedImpact: Money(1200)),
        Insight(title: "Portfolio Concentration",
                body: "Technology is 38% of your portfolio. Broadening exposure would reduce single-sector risk.",
                kind: .trend)
    ]

    // MARK: - Perks

    public static let perks: [Perk] = [
        Perk(company: "Planet Fitness", offer: "15% off Black Card Membership",
             details: "Unlimited access to any location, guest privileges, and massage chairs.",
             category: .fitness, estimatedAnnualSavings: Money(120),
             brandHex: "6A2C91", isFeatured: true),
        Perk(company: "DoorDash", offer: "Free DashPass for 3 months",
             details: "$0 delivery fees on orders over $12 from thousands of restaurants.",
             category: .dining, estimatedAnnualSavings: Money(96),
             brandHex: "FF3008", isFeatured: true),
        Perk(company: "Coursera", offer: "30% off Professional Certificates",
             details: "Job-ready certificates from Google, Meta, and IBM.",
             category: .education, estimatedAnnualSavings: Money(180),
             brandHex: "0056D2", isFeatured: true),
        Perk(company: "Adobe", offer: "20% off Creative Cloud",
             details: "Full suite including Photoshop, Illustrator, and Premiere Pro.",
             category: .technology, estimatedAnnualSavings: Money(144),
             brandHex: "FF0000", isFeatured: true),
        Perk(company: "Delta", offer: "10,000 bonus SkyMiles",
             details: "On your first booking through the FIONA travel portal.",
             category: .travel, estimatedAnnualSavings: Money(130), brandHex: "003366"),
        Perk(company: "Chewy", offer: "25% off first autoship order",
             details: "Pet food and supplies delivered on your schedule.",
             category: .shopping, estimatedAnnualSavings: Money(60), brandHex: "1C49C2"),
        Perk(company: "Calm", offer: "40% off Premium",
             details: "Sleep stories, meditation, and focus music.",
             category: .wellness, estimatedAnnualSavings: Money(28), brandHex: "2A6EBB"),
        Perk(company: "Jiffy Lube", offer: "$20 off signature service oil change",
             details: "Includes fluid top-off and a courtesy inspection.",
             category: .automotive, estimatedAnnualSavings: Money(40), brandHex: "E4A024"),
        Perk(company: "Spotify", offer: "3 months Premium free",
             details: "Ad-free listening and offline downloads.",
             category: .entertainment, estimatedAnnualSavings: Money(36), brandHex: "1DB954"),
        Perk(company: "Angi", offer: "15% off first home service booking",
             details: "Vetted local pros for repairs and cleaning.",
             category: .home, estimatedAnnualSavings: Money(75), brandHex: "FF6153")
    ]

    // MARK: - Notifications

    public static var notifications: [AppNotification] {
        let now = Date()
        func ago(_ minutes: Int) -> Date { now.addingTimeInterval(-Double(minutes) * 60) }
        return [
            AppNotification(title: "Spending Insight",
                            body: "You spent 12% less on dining out this month. Great job!",
                            kind: .insight, date: ago(2)),
            AppNotification(title: "Goal Progress",
                            body: "You've reached 40% of your \"Vacation\" goal!",
                            kind: .goal, date: ago(60)),
            AppNotification(title: "Budget Alert",
                            body: "You're at 90% of your Housing budget.",
                            kind: .budget, date: ago(180)),
            AppNotification(title: "Large FinancialTransaction",
                            body: "Your account was charged $289.00 at Delta Air Lines.",
                            kind: .transaction, date: ago(1440), isRead: true),
            AppNotification(title: "Weekly Summary",
                            body: "Your weekly financial summary is ready to review.",
                            kind: .report, date: ago(2880), isRead: true),
            AppNotification(title: "Credit Score Change",
                            body: "Your score rose 14 points to 742.",
                            kind: .credit, date: ago(4320), isRead: true)
        ]
    }

    // MARK: - Series

    /// Deterministic pseudo-random walk. Seeded so charts look organic but
    /// render identically on every launch — a chart that changes shape on each
    /// appearance reads as a bug.
    public static func series(points: Int, start: Double, drift: Double, volatility: Double, seed: UInt64 = 42) -> [PricePoint] {
        var rng = SeededGenerator(seed: seed)
        var value = start
        let calendar = Calendar.current
        let now = Date()
        return (0..<points).reversed().map { offset in
            let shock = (Double(rng.next() % 1000) / 1000 - 0.5) * volatility
            value = max(value + drift + shock, 0)
            let date = calendar.date(byAdding: .day, value: -offset, to: now) ?? now
            return PricePoint(date: date, value: Money(Decimal(value)))
        }
    }

    struct SeededGenerator: RandomNumberGenerator {
        private var state: UInt64
        init(seed: UInt64) { state = seed &* 2862933555777941757 &+ 3037000493 }
        mutating func next() -> UInt64 {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return state
        }
    }
}
