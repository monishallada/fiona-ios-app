import XCTest
@testable import FionaKit

/// Guards the seed data against silent drift.
///
/// These figures appear on the dashboard, so a change here is a visible change
/// in the app. Pinning them means an edit to the mock store fails loudly
/// instead of quietly moving the headline numbers.
final class MockDataTests: XCTestCase {
    func testAccountListMatchesTheDesign() {
        XCTAssertEqual(MockData.accounts.count, 4)
        XCTAssertEqual(MockData.accounts.map(\.institution),
                       ["Chase", "Bank of America", "Vanguard", "American Express"])
    }

    func testAssetsMatchTheHeadlineTotalBalance() {
        let breakdown = NetWorthCalculator.breakdown(for: MockData.accounts)
        XCTAssertEqual(breakdown.assets, Money(24530.00))
    }

    func testNetWorthSubtractsTheCreditCard() {
        let breakdown = NetWorthCalculator.breakdown(for: MockData.accounts)
        XCTAssertEqual(breakdown.liabilities, Money(1234.56))
        XCTAssertEqual(breakdown.netWorth, Money(23295.44))
    }

    func testMonthlyIncomeAndSpendProduceTheDesignsCashFlow() {
        let transactions = MockData.transactions
        let income = BudgetEngine.totalIncome(transactions)
        let spend = BudgetEngine.totalSpend(transactions)
        XCTAssertEqual(income, Money(5700.00))
        XCTAssertEqual(spend, Money(4480.00))
        XCTAssertEqual(income - spend, Money(1220.00))
    }

    func testGoalPercentagesMatchTheDesign() {
        XCTAssertEqual(MockData.goals.map(\.percentComplete), [28, 35, 40, 30])
    }

    func testBudgetSummaryMatchesTheDesign() {
        XCTAssertEqual(MockData.budget.totalBudgeted, Money(3300))
        XCTAssertEqual(MockData.budget.totalSpent, Money(2500))
    }
}
