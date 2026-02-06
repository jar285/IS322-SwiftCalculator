//
//  CalculatorViewModelSwiftTests.swift
//  JRcalculatorTests
//
//  Created by Franklin D. Rosario Abreu on 2/5/26.
//
//  Swift Testing framework version of ViewModel tests.
//  This framework properly handles @MainActor isolation.
//

import Testing
@testable import JRcalculator

@MainActor
@Suite("CalculatorViewModel Tests")
struct CalculatorViewModelSwiftTests {
    
    // MARK: - Digit Entry Tests
    
    @Test("Digit entry builds number correctly")
    func digitEntry_buildsNumber() {
        let vm = CalculatorViewModel()
        vm.handleInput("1")
        vm.handleInput("2")
        vm.handleInput("3")
        #expect(vm.display == "123")
    }
    
    // MARK: - Decimal Entry Tests
    
    @Test("Decimal entry allows single decimal only")
    func decimalEntry_allowsSingleDecimal() {
        let vm = CalculatorViewModel()
        vm.handleInput("1")
        vm.handleInput(".")
        vm.handleInput("5")
        #expect(vm.display == "1.5")
        
        // Second decimal should be ignored
        vm.handleInput(".")
        vm.handleInput("2")
        #expect(vm.display == "1.52")
    }
    
    // MARK: - Clear Tests
    
    @Test("Clear resets all state")
    func clear_resetsState() {
        let vm = CalculatorViewModel()
        vm.handleInput("9")
        vm.handleInput("+")
        vm.handleInput("1")
        vm.handleInput("C")
        #expect(vm.display == "0")
        
        // Should accept new input after clear
        vm.handleInput("2")
        #expect(vm.display == "2")
    }
    
    // MARK: - Backspace Tests
    
    @Test("Backspace removes last digit")
    func backspace_removesLastDigit() {
        let vm = CalculatorViewModel()
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("⌫")
        #expect(vm.display == "9")
    }
    
    @Test("Backspace on zero is no-op")
    func backspace_onZero_isNoop() {
        let vm = CalculatorViewModel()
        #expect(vm.display == "0")
        vm.handleInput("⌫")
        #expect(vm.display == "0")
    }
    
    // MARK: - Toggle Sign Tests
    
    @Test("Toggle sign negates value")
    func toggleSign_negatesValue() {
        let vm = CalculatorViewModel()
        vm.handleInput("9")
        vm.handleInput("+/-")
        #expect(vm.display == "-9")
        
        vm.handleInput("+/-")
        #expect(vm.display == "9")
    }
    
    @Test("Toggle sign on zero is no-op")
    func toggleSign_onZero_isNoop() {
        let vm = CalculatorViewModel()
        vm.handleInput("C")
        vm.handleInput("+/-")
        #expect(vm.display == "0")
    }
    
    // MARK: - Percent Tests
    
    @Test("Percent converts to fraction")
    func percent_convertsToFraction() {
        let vm = CalculatorViewModel()
        vm.handleInput("5")
        vm.handleInput("0")
        vm.handleInput("%")
        #expect(vm.display == "0.5")
    }
    
    // MARK: - Operator Tests
    
    @Test("Equals applies pending operator")
    func equals_appliesPendingOperator() {
        let vm = CalculatorViewModel()
        vm.handleInput("8")
        vm.handleInput("÷")
        vm.handleInput("2")
        vm.handleInput("=")
        #expect(vm.display == "4")
    }
    
    // MARK: - Error Handling Tests
    
    @Test("Division by zero sets error and clear recovers")
    func divisionByZero_setsError_andClearRecovers() {
        let vm = CalculatorViewModel()
        vm.handleInput("9")
        vm.handleInput("÷")
        vm.handleInput("0")
        vm.handleInput("=")
        #expect(vm.display == "Error")
        
        vm.handleInput("C")
        #expect(vm.display == "0")
        
        vm.handleInput("1")
        #expect(vm.display == "1")
    }
    
    // MARK: - Chaining Tests
    
    @Test("Chaining operations evaluates left-to-right")
    func chaining_leftToRight_matchesCurrentModel() {
        let vm = CalculatorViewModel()
        vm.handleInput("2")
        vm.handleInput("+")
        vm.handleInput("3")
        vm.handleInput("×")
        vm.handleInput("4")
        vm.handleInput("=")
        #expect(vm.display == "20")
    }
    
    // MARK: - Sprint 02: Edge Cases
    
    @Test("Multiple decimals - only first is accepted")
    func multipleDecimals_onlyFirstAccepted() {
        let vm = CalculatorViewModel()
        vm.handleInput("1")
        vm.handleInput(".")
        vm.handleInput("2")
        vm.handleInput(".")  // Should be ignored
        vm.handleInput("3")
        vm.handleInput(".")  // Should be ignored
        vm.handleInput("4")
        #expect(vm.display == "1.234")
    }
    
    @Test("Backspace to empty shows zero")
    func backspace_toEmpty_showsZero() {
        let vm = CalculatorViewModel()
        vm.handleInput("5")
        vm.handleInput("⌫")
        #expect(vm.display == "0")
    }
    
    @Test("Backspace to negative sign shows zero")
    func backspace_toNegativeSign_showsZero() {
        let vm = CalculatorViewModel()
        vm.handleInput("5")
        vm.handleInput("+/-")  // Display: -5
        vm.handleInput("⌫")    // Remove 5, left with "-"
        #expect(vm.display == "0")
    }
    
    @Test("Repeated operator updates to last pressed")
    func repeatedOperator_updatesOperator() {
        let vm = CalculatorViewModel()
        vm.handleInput("5")
        vm.handleInput("+")
        vm.handleInput("−")  // Change to subtract
        vm.handleInput("×")  // Change to multiply
        vm.handleInput("3")
        vm.handleInput("=")
        #expect(vm.display == "15")  // 5 × 3 = 15
    }
    
    @Test("Error state clears on new digit or clear")
    func errorState_clearsOnNewDigitOrClear() {
        let vm = CalculatorViewModel()
        // Trigger error
        vm.handleInput("9")
        vm.handleInput("÷")
        vm.handleInput("0")
        vm.handleInput("=")
        #expect(vm.display == "Error")
        
        // Pressing a digit clears error and starts fresh with that digit
        vm.handleInput("5")
        #expect(vm.display == "5")
        
        // Start over with error
        vm.handleInput("C")
        vm.handleInput("9")
        vm.handleInput("÷")
        vm.handleInput("0")
        vm.handleInput("=")
        #expect(vm.display == "Error")
        
        // Clear should recover
        vm.handleInput("C")
        #expect(vm.display == "0")
    }
    
    @Test("Decimal at start creates 0.x")
    func decimal_atStart_createsZeroPoint() {
        let vm = CalculatorViewModel()
        vm.handleInput(".")
        vm.handleInput("5")
        #expect(vm.display == "0.5")
    }
    
    @Test("Operator after equals uses result")
    func operator_afterEquals_usesResult() {
        let vm = CalculatorViewModel()
        vm.handleInput("2")
        vm.handleInput("+")
        vm.handleInput("3")
        vm.handleInput("=")
        #expect(vm.display == "5")
        
        vm.handleInput("+")
        vm.handleInput("1")
        vm.handleInput("=")
        #expect(vm.display == "6")  // 5 + 1 = 6
    }
    
    @Test("Large number displays correctly")
    func largeNumber_displaysCorrectly() {
        let vm = CalculatorViewModel()
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("9")
        #expect(vm.display == "999999999")
    }
    
    // MARK: - Sprint 03: History Tests
    
    @Test("History appends on valid equals")
    func history_appendsOnValidEquals() {
        let vm = CalculatorViewModel()
        #expect(vm.history.isEmpty)
        
        vm.handleInput("5")
        vm.handleInput("+")
        vm.handleInput("3")
        vm.handleInput("=")
        
        #expect(vm.history.count == 1)
        #expect(vm.history.first?.expression == "5 + 3")
        #expect(vm.history.first?.result == "8")
    }
    
    @Test("History does not append on error result")
    func history_doesNotAppendOnErrorResult() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("9")
        vm.handleInput("÷")
        vm.handleInput("0")
        vm.handleInput("=")
        
        #expect(vm.display == "Error")
        #expect(vm.history.isEmpty)
    }
    
    @Test("History does not append without pending operation")
    func history_doesNotAppendWithoutPendingOperation() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("5")
        vm.handleInput("=")  // No pending operator
        
        #expect(vm.history.isEmpty)
    }
    
    @Test("Clear history removes all entries")
    func clearHistory_removesAllEntries() {
        let vm = CalculatorViewModel()
        
        // Add some history
        vm.handleInput("1")
        vm.handleInput("+")
        vm.handleInput("2")
        vm.handleInput("=")
        
        vm.handleInput("3")
        vm.handleInput("×")
        vm.handleInput("4")
        vm.handleInput("=")
        
        #expect(vm.history.count == 2)
        
        vm.clearHistory()
        
        #expect(vm.history.isEmpty)
    }
    
    @Test("Load from history sets display")
    func loadFromHistory_setsDisplay() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("5")
        vm.handleInput("+")
        vm.handleInput("3")
        vm.handleInput("=")
        
        #expect(vm.display == "8")
        
        // Do another calculation
        vm.handleInput("C")
        vm.handleInput("1")
        vm.handleInput("0")
        
        #expect(vm.display == "10")
        
        // Load from history
        vm.loadFromHistory("8")
        
        #expect(vm.display == "8")
    }
    
    @Test("History tracks multiple calculations")
    func history_tracksMultipleCalculations() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("2")
        vm.handleInput("+")
        vm.handleInput("3")
        vm.handleInput("=")
        
        vm.handleInput("1")
        vm.handleInput("0")
        vm.handleInput("×")
        vm.handleInput("5")
        vm.handleInput("=")
        
        vm.handleInput("1")
        vm.handleInput("0")
        vm.handleInput("0")
        vm.handleInput("÷")
        vm.handleInput("4")
        vm.handleInput("=")
        
        #expect(vm.history.count == 3)
        #expect(vm.history[0].expression == "2 + 3")
        #expect(vm.history[0].result == "5")
        #expect(vm.history[1].expression == "10 × 5")
        #expect(vm.history[1].result == "50")
        #expect(vm.history[2].expression == "100 ÷ 4")
        #expect(vm.history[2].result == "25")
    }
    
    @Test("History shows correct operator symbols")
    func history_showsCorrectOperatorSymbols() {
        let vm = CalculatorViewModel()
        
        // Test subtraction
        vm.handleInput("9")
        vm.handleInput("−")
        vm.handleInput("4")
        vm.handleInput("=")
        
        #expect(vm.history.last?.expression == "9 − 4")
    }
    
    // MARK: - Sprint 04: Memory Function Tests
    
    @Test("Memory recall with empty memory returns zero")
    func memoryRecall_emptyMemory_returnsZero() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("5")  // Display shows 5
        vm.handleInput("MR") // Recall empty memory
        
        #expect(vm.display == "0")
        #expect(vm.memoryValue == 0)
    }
    
    @Test("Memory add stores current value")
    func memoryAdd_storesValue() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("4")
        vm.handleInput("2")
        vm.handleInput("M+")
        
        #expect(vm.memoryValue == 42)
        #expect(vm.hasMemory == true)
    }
    
    @Test("Memory add accumulates values")
    func memoryAdd_accumulatesValues() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("1")
        vm.handleInput("0")
        vm.handleInput("M+")  // Memory = 10
        
        vm.handleInput("C")
        vm.handleInput("5")
        vm.handleInput("M+")  // Memory = 15
        
        #expect(vm.memoryValue == 15)
        
        vm.handleInput("MR")
        #expect(vm.display == "15")
    }
    
    @Test("Memory subtract subtracts from memory")
    func memorySubtract_subtractsFromMemory() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("2")
        vm.handleInput("0")
        vm.handleInput("M+")  // Memory = 20
        
        vm.handleInput("C")
        vm.handleInput("7")
        vm.handleInput("M−")  // Memory = 13
        
        #expect(vm.memoryValue == 13)
        #expect(vm.hasMemory == true)
    }
    
    @Test("Memory clear resets memory to zero")
    func memoryClear_resetsMemory() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("5")
        vm.handleInput("0")
        vm.handleInput("M+")  // Memory = 50
        #expect(vm.hasMemory == true)
        
        vm.handleInput("MC")
        
        #expect(vm.memoryValue == 0)
        #expect(vm.hasMemory == false)
    }
    
    @Test("Memory recall sets display to stored value")
    func memoryRecall_setsDisplay() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("9")
        vm.handleInput("9")
        vm.handleInput("M+")  // Memory = 99
        
        vm.handleInput("C")
        vm.handleInput("1")
        vm.handleInput("2")
        vm.handleInput("3")
        #expect(vm.display == "123")
        
        vm.handleInput("MR")
        #expect(vm.display == "99")
    }
    
    @Test("hasMemory is true after memory store")
    func hasMemory_trueAfterStore() {
        let vm = CalculatorViewModel()
        
        #expect(vm.hasMemory == false)
        
        vm.handleInput("5")
        vm.handleInput("M+")
        
        #expect(vm.hasMemory == true)
    }
    
    @Test("hasMemory is false after memory clear")
    func hasMemory_falseAfterClear() {
        let vm = CalculatorViewModel()
        
        vm.handleInput("5")
        vm.handleInput("M+")
        #expect(vm.hasMemory == true)
        
        vm.handleInput("MC")
        #expect(vm.hasMemory == false)
    }
}
