import XCTest
@testable import SwiftUIComponents

final class SwiftUIComponentsTests: XCTestCase {
    func testINRFormattingContainsRupeeSymbol() {
        XCTAssertTrue(1234.5.asINR.contains("₹"))
    }

    func testChartPointStoresValues() {
        let point = ChartPoint(label: "Mon", value: 42)
        XCTAssertEqual(point.label, "Mon")
        XCTAssertEqual(point.value, 42)
    }

    func testEmailValidation() {
        XCTAssertTrue(Validators.isValidEmail("arun@example.com"))
        XCTAssertFalse(Validators.isValidEmail("arun@example"))
        XCTAssertFalse(Validators.isValidEmail("arun example.com"))
        XCTAssertFalse(Validators.isValidEmail("@example.com"))
        XCTAssertFalse(Validators.isValidEmail(""))
    }

    func testIndianMobileValidation() {
        XCTAssertTrue(Validators.isValidIndianMobile("9876543210"))
        XCTAssertTrue(Validators.isValidIndianMobile("+91 98765 43210"))
        XCTAssertTrue(Validators.isValidIndianMobile("09876543210"))
        XCTAssertFalse(Validators.isValidIndianMobile("1234567890"))
        XCTAssertFalse(Validators.isValidIndianMobile("98765"))
    }

    func testPasswordIssues() {
        XCTAssertTrue(Validators.passwordIssues("passw0rd").isEmpty)
        XCTAssertEqual(Validators.passwordIssues("short").count, 2)
        XCTAssertEqual(Validators.passwordIssues("longenough").count, 1)
    }

    func testAmountValidation() {
        XCTAssertTrue(Validators.isValidAmount("1,500"))
        XCTAssertFalse(Validators.isValidAmount("0"))
        XCTAssertFalse(Validators.isValidAmount("-5"))
        XCTAssertFalse(Validators.isValidAmount("abc"))
        XCTAssertFalse(Validators.isValidAmount("2000", maximum: 1000))
    }

    func testThemePresetsDiffer() {
        XCTAssertNotEqual(Theme.standard.primary, Theme.teal.primary)
        XCTAssertEqual(Theme.standard.cornerRadius, AppTheme.cornerRadius)
    }

    func testToastIdentity() {
        let a = ToastItem(message: "Saved")
        let b = ToastItem(message: "Saved")
        XCTAssertNotEqual(a, b) // distinct presentations, even with equal text
    }

    func testSparklinePointsAreNormalised() {
        let points = SparklineView.points(values: [0, 10], size: CGSize(width: 100, height: 40))
        XCTAssertEqual(points.count, 2)
        XCTAssertEqual(points.first?.y, 40)
        XCTAssertEqual(points.last?.y, 0)
        XCTAssertTrue(SparklineView.points(values: [5], size: .zero).isEmpty)
    }

    func testValidatorsRejectLookalikes() {
        XCTAssertFalse(Validators.isValidEmail("a@.com"))
        XCTAssertFalse(Validators.isValidEmail("a@b..com"))
        XCTAssertFalse(Validators.isValidIndianMobile("call 9876543210"))
        XCTAssertFalse(Validators.isValidAmount("inf"))
        XCTAssertFalse(Validators.isValidAmount("1e5"))
        XCTAssertFalse(Validators.isValidAmount("1.234"))
        XCTAssertTrue(Validators.isValidAmount("1,500.50"))
    }

    func testIntINRFormatting() {
        XCTAssertTrue(4215.asINR.contains("₹"))
        XCTAssertEqual(Double.nan.asINR, "₹—")
    }

    func testSparklineIgnoresNonFiniteValues() {
        let points = SparklineView.points(values: [0, .nan, 10],
                                          size: CGSize(width: 100, height: 40))
        XCTAssertEqual(points.count, 3)
        XCTAssertTrue(points.allSatisfy { $0.x.isFinite && $0.y.isFinite })
    }
}
