import XCTest
@testable import FionaKit

final class NetWorthTests: XCTestCase {
    private func account(_ type: AccountType, _ balance: Money) -> Account {
        Account(institution: "Test", name: "Test", type: type, mask: "0000",
                balance: balance, brandHex: "000000")
    }

    func testNetWorthSubtractsLiabilities() {
        let accounts = [
            account(.checking, Money(3240.50)),
            account(.savings, Money(8642.30)),
            account(.investment, Money(12647.20)),
            account(.creditCard, Money(-1234.56))
        ]
        let result = NetWorthCalculator.breakdown(for: accounts)
        XCTAssertEqual(result.assets, Money(24530.00))
        XCTAssertEqual(result.liabilities, Money(1234.56))
        XCTAssertEqual(result.netWorth, Money(23295.44))
    }

    func testLiabilitiesReportedAsPositiveMagnitude() {
        let result = NetWorthCalculator.breakdown(for: [account(.mortgage, Money(-350_000))])
        XCTAssertEqual(result.liabilities, Money(350_000))
        XCTAssertEqual(result.netWorth, Money(-350_000))
    }

    func testEmptyAccountsIsZero() {
        let result = NetWorthCalculator.breakdown(for: [])
        XCTAssertEqual(result.netWorth, .zero)
    }

    func testPercentChangeFromZeroIsNil() {
        XCTAssertNil(NetWorthCalculator.percentChange(from: .zero, to: Money(100)))
    }

    func testPercentChange() {
        let change = NetWorthCalculator.percentChange(from: Money(1000), to: Money(1087))
        XCTAssertEqual(change ?? 0, 8.7, accuracy: 0.001)
    }
}

final class BudgetEngineTests: XCTestCase {
    private func spend(_ merchant: String, _ amount: Money, _ category: TransactionCategory) -> FinancialTransaction {
        FinancialTransaction(merchant: merchant, date: Date(), amount: amount,
                    category: category, accountId: UUID())
    }

    func testFiftyThirtyTwentySplit() {
        let allocation = BudgetEngine.fiftyThirtyTwenty(income: Money(5000))
        XCTAssertEqual(allocation.needs, Money(2500))
        XCTAssertEqual(allocation.wants, Money(1500))
        XCTAssertEqual(allocation.savings, Money(1000))
    }

    func testSpendByCategoryExcludesIncome() {
        let transactions = [
            spend("Whole Foods", Money(-87.64), .food),
            spend("Employer", Money(2850), .income),
            spend("Trader Joes", Money(-42.36), .food)
        ]
        let totals = BudgetEngine.spendByCategory(transactions)
        XCTAssertEqual(totals[.food], Money(130.00))
        XCTAssertNil(totals[.income])
    }

    func testHiddenTransactionsExcluded() {
        var hidden = spend("Hidden", Money(-500), .shopping)
        hidden.isHidden = true
        let totals = BudgetEngine.spendByCategory([hidden, spend("Visible", Money(-20), .shopping)])
        XCTAssertEqual(totals[.shopping], Money(20))
    }

    func testTotalIncome() {
        let transactions = [spend("Job", Money(2850), .income), spend("Coffee", Money(-5.45), .dining)]
        XCTAssertEqual(BudgetEngine.totalIncome(transactions), Money(2850))
    }
}

final class DebtPayoffTests: XCTestCase {
    private var debts: [Debt] {
        [
            Debt(name: "Amex", kind: .creditCard, balance: Money(1234.56), apr: 22.99, minimumPayment: Money(45)),
            Debt(name: "Student Loan", kind: .studentLoan, balance: Money(18500), apr: 5.5, minimumPayment: Money(210)),
            Debt(name: "Auto", kind: .autoLoan, balance: Money(9800), apr: 7.25, minimumPayment: Money(320))
        ]
    }

    func testAvalancheOrdersByRateDescending() {
        let ordered = DebtPayoffPlanner.order(debts, by: .avalanche)
        XCTAssertEqual(ordered.map(\.apr), [22.99, 7.25, 5.5])
    }

    func testSnowballOrdersByBalanceAscending() {
        let ordered = DebtPayoffPlanner.order(debts, by: .snowball)
        XCTAssertEqual(ordered.first?.name, "Amex")
        XCTAssertEqual(ordered.last?.name, "Student Loan")
    }

    func testPlanReturnsNilWhenBudgetBelowMinimums() {
        let plan = DebtPayoffPlanner.plan(debts: debts, monthlyBudget: Money(100), strategy: .avalanche)
        XCTAssertNil(plan, "A budget under the required minimums has no valid plan")
    }

    func testPlanCompletesWithAdequateBudget() {
        let plan = DebtPayoffPlanner.plan(debts: debts, monthlyBudget: Money(900), strategy: .avalanche)
        XCTAssertNotNil(plan)
        XCTAssertGreaterThan(plan?.monthsToDebtFree ?? 0, 0)
        XCTAssertLessThan(plan?.monthsToDebtFree ?? 999, 600)
    }

    func testAvalancheCostsLessInterestThanSnowball() {
        let avalanche = DebtPayoffPlanner.plan(debts: debts, monthlyBudget: Money(900), strategy: .avalanche)
        let snowball = DebtPayoffPlanner.plan(debts: debts, monthlyBudget: Money(900), strategy: .snowball)
        XCTAssertLessThanOrEqual(
            avalanche?.totalInterest.amount ?? 0,
            snowball?.totalInterest.amount ?? 0,
            "Avalanche targets the highest rate, so it must not cost more interest"
        )
    }

    func testNoDebtsYieldsImmediatePayoff() {
        let plan = DebtPayoffPlanner.plan(debts: [], monthlyBudget: Money(500), strategy: .avalanche)
        XCTAssertEqual(plan?.monthsToDebtFree, 0)
    }
}

final class PortfolioAnalyticsTests: XCTestCase {
    private var holdings: [Holding] {
        [
            Holding(symbol: "AAPL", name: "Apple", shares: 20,
                    costBasisPerShare: Money(150), currentPrice: Money(200),
                    previousClose: Money(198), assetClass: .stock, sector: .technology,
                    dividendYield: 0.5),
            Holding(symbol: "VOO", name: "Vanguard S&P 500", shares: 10,
                    costBasisPerShare: Money(400), currentPrice: Money(430),
                    previousClose: Money(428), assetClass: .etf, sector: .diversified,
                    dividendYield: 1.3)
        ]
    }

    func testTotalValue() {
        XCTAssertEqual(PortfolioAnalytics.totalValue(holdings), Money(8300))
    }

    func testTotalGain() {
        // Apple: 20 * 50 = 1000. VOO: 10 * 30 = 300.
        XCTAssertEqual(PortfolioAnalytics.totalGain(holdings), Money(1300))
    }

    func testDayGain() {
        // Apple: 20 * 2 = 40. VOO: 10 * 2 = 20.
        XCTAssertEqual(PortfolioAnalytics.dayGain(holdings), Money(60))
    }

    func testTotalReturnPercent() {
        XCTAssertEqual(PortfolioAnalytics.totalReturnPercent(holdings), 18.571, accuracy: 0.01)
    }

    func testAllocationSumsToWhole() {
        let slices = PortfolioAnalytics.allocationByAssetClass(holdings)
        XCTAssertEqual(slices.reduce(0) { $0 + $1.fraction }, 1.0, accuracy: 0.001)
    }

    func testEmptyPortfolioDoesNotDivideByZero() {
        XCTAssertEqual(PortfolioAnalytics.totalReturnPercent([]), 0)
        XCTAssertEqual(PortfolioAnalytics.diversificationScore([]), 0)
        XCTAssertEqual(PortfolioAnalytics.dividendYield([]), 0)
    }

    func testSingleHoldingIsUndiversified() {
        XCTAssertEqual(PortfolioAnalytics.diversificationScore([holdings[0]]), 0)
    }

    func testAnnualizedReturnNilForShortPeriod() {
        XCTAssertNil(PortfolioAnalytics.annualizedReturn(holdings, overMonths: 0))
    }
}

final class CreditSimulatorTests: XCTestCase {
    private var profile: CreditProfile {
        CreditProfile(score: 720, previousScore: 712, utilization: 0.34,
                      onTimePaymentRate: 1.0, averageAccountAgeMonths: 52,
                      openAccounts: 6, hardInquiries: 1,
                      totalCreditLimit: Money(20000), totalRevolvingBalance: Money(6800))
    }

    func testPayingDownRevolvingRaisesScore() {
        let result = CreditSimulator.simulate(profile: profile, action: .payDownRevolving(Money(5000)))
        XCTAssertGreaterThan(result.delta, 0)
        XCTAssertGreaterThan(result.projectedScore, profile.score)
    }

    func testMissedPaymentIsTheHeaviestPenalty() {
        let missed = CreditSimulator.simulate(profile: profile, action: .missPayment)
        let inquiry = CreditSimulator.simulate(profile: profile, action: .hardInquiry)
        XCTAssertLessThan(missed.delta, inquiry.delta)
    }

    func testScoreNeverExceedsBureauBounds() {
        let high = CreditProfile(score: 845, previousScore: 840, utilization: 0.50,
                                 onTimePaymentRate: 1.0, averageAccountAgeMonths: 120,
                                 openAccounts: 8, hardInquiries: 0,
                                 totalCreditLimit: Money(50000), totalRevolvingBalance: Money(25000))
        let result = CreditSimulator.simulate(profile: high, action: .payDownRevolving(Money(25000)))
        XCTAssertLessThanOrEqual(result.projectedScore, 850)
    }

    func testScoreNeverFallsBelowFloor() {
        let low = CreditProfile(score: 320, previousScore: 340, utilization: 0.95,
                                onTimePaymentRate: 0.7, averageAccountAgeMonths: 8,
                                openAccounts: 2, hardInquiries: 6,
                                totalCreditLimit: Money(2000), totalRevolvingBalance: Money(1900))
        let result = CreditSimulator.simulate(profile: low, action: .missPayment)
        XCTAssertGreaterThanOrEqual(result.projectedScore, 300)
    }

    func testHighUtilizationProducesRecommendation() {
        let items = CreditSimulator.recommendations(for: profile)
        XCTAssertTrue(items.contains { $0.contains("30%") })
    }
}

final class CashFlowTests: XCTestCase {
    func testCashOnHandExcludesInvestments() {
        let accounts = [
            Account(institution: "Chase", name: "Checking", type: .checking, mask: "1234",
                    balance: Money(3240.50), brandHex: "000000"),
            Account(institution: "Vanguard", name: "Brokerage", type: .investment, mask: "9012",
                    balance: Money(12647.20), brandHex: "000000")
        ]
        XCTAssertEqual(CashFlowProjector.cashOnHand(for: accounts), Money(3240.50))
    }

    func testProjectionFlagsNegativeBalance() {
        let accounts = [Account(institution: "Chase", name: "Checking", type: .checking,
                                mask: "1234", balance: Money(400), brandHex: "000000")]
        let bills = [Bill(name: "Rent", amount: Money(1500),
                          dueDate: Date().addingTimeInterval(86400 * 3))]
        let projection = CashFlowProjector.project(
            accounts: accounts, bills: bills, expectedIncome: .zero,
            through: Date().addingTimeInterval(86400 * 7)
        )
        XCTAssertTrue(projection.willGoNegative)
    }

    func testRunwayNilWhenNoExpenses() {
        XCTAssertNil(CashFlowProjector.runwayMonths(cash: Money(10000), monthlyExpenses: .zero))
    }
}

final class TransferHandlingTests: XCTestCase {
    private func make(_ merchant: String, _ amount: Money, _ category: TransactionCategory) -> FinancialTransaction {
        FinancialTransaction(merchant: merchant, date: Date(), amount: amount,
                             category: category, accountId: UUID())
    }

    func testTransfersAreNotSpending() {
        let transactions = [
            make("Groceries", Money(-100), .food),
            make("Transfer to Savings", Money(-200), .transfer)
        ]
        XCTAssertEqual(BudgetEngine.totalSpend(transactions), Money(100),
                       "Moving money to your own savings is not an expense")
    }

    func testTransfersExcludedFromCategoryTotals() {
        let transactions = [make("Transfer to Savings", Money(-200), .transfer)]
        XCTAssertNil(BudgetEngine.spendByCategory(transactions)[.transfer])
    }
}
