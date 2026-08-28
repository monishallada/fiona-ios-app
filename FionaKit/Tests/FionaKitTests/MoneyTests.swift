import XCTest
@testable import FionaKit

final class MoneyTests: XCTestCase {
    func testDecimalArithmeticDoesNotDrift() {
        // The canonical binary-floating-point failure: 0.1 + 0.2 != 0.3.
        let sum = Money(0.1) + Money(0.2)
        XCTAssertEqual(sum, Money(0.3))
    }

    func testSummingManySmallAmountsStaysExact() {
        let cents = Array(repeating: Money(0.01), count: 100)
        XCTAssertEqual(Money.sum(cents), Money(1.00))
    }

    func testSubtraction() {
        XCTAssertEqual(Money(100) - Money(87.64), Money(12.36))
    }

    func testFractionOfZeroTotalIsZeroNotCrash() {
        XCTAssertEqual(Money(50).fraction(of: .zero), 0)
    }

    func testFractionClampsAboveOne() {
        XCTAssertEqual(Money(150).fraction(of: Money(100)), 1.0)
    }

    func testDivisionByZeroReturnsZero() {
        XCTAssertEqual(Money(100) / 0, .zero)
    }

    func testMagnitudeOfNegative() {
        XCTAssertEqual(Money(-87.64).magnitude, Money(87.64))
    }

    func testFormattedSignedShowsDirection() {
        XCTAssertEqual(Money(2850).formattedSigned, "+$2,850.00")
        XCTAssertEqual(Money(-87.64).formattedSigned, "-$87.64")
    }

    func testFormattedWholeDropsCents() {
        XCTAssertEqual(Money(24530.49).formattedWhole, "$24,530")
    }

    func testCompactFormatting() {
        XCTAssertEqual(Money(24530).formattedCompact, "$24.5K")
        XCTAssertEqual(Money(1_480_000).formattedCompact, "$1.5M")
    }

    func testCompactFormattingRoundsHalfToEven() {
        // 1.25 sits exactly on the boundary; Foundation rounds half-to-even.
        XCTAssertEqual(Money(1_250_000).formattedCompact, "$1.2M")
    }

    func testAmountsUnderTenThousandKeepCents() {
        XCTAssertEqual(Money(3240.50).formattedCompact, "$3,240.50")
    }
}
