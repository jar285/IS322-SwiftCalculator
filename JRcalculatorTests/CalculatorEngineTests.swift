import XCTest
@testable import JRcalculator

final class CalculatorEngineTests: XCTestCase {
    func test_apply_add_returnsSum() {
        let result = CalculatorEngine.apply(2, 3, op: .add)
        XCTAssertEqual(try? result.get(), 5)
    }

    func test_apply_subtract_returnsDifference() {
        let result = CalculatorEngine.apply(10, 4, op: .subtract)
        XCTAssertEqual(try? result.get(), 6)
    }

    func test_apply_multiply_returnsProduct() {
        let result = CalculatorEngine.apply(7, 8, op: .multiply)
        XCTAssertEqual(try? result.get(), 56)
    }

    func test_apply_divide_returnsQuotient() {
        let result = CalculatorEngine.apply(12, 4, op: .divide)
        XCTAssertEqual(try? result.get(), 3)
    }

    func test_apply_divideByZero_returnsError() {
        let result = CalculatorEngine.apply(9, 0, op: .divide)
        switch result {
        case .success:
            XCTFail("Expected failure")
        case .failure(let error):
            XCTAssertEqual(error, .divisionByZero)
        }
    }
}
