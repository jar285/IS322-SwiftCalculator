//
//  CalculatorViewModel.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/4/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class CalculatorViewModel: ObservableObject {
    @Published private(set) var display: String = "0"
    @Published private(set) var history: [HistoryEntry] = []
    @Published private(set) var memoryValue: Double = 0
    @Published private(set) var hasMemory: Bool = false

    private var storedValue: Double?
    private var pendingOperator: CalculatorOperator?
    private var isEnteringNumber = false
    private var hasDecimal = false
    private var isError = false
    
    // Track expression components for history
    private var expressionLHS: String?
    private var expressionOperator: CalculatorOperator?

    func handleInput(_ title: String) {
        switch title {
        case "0"..."9":
            inputDigit(title)
        case ".":
            inputDecimal()
        case "C":
            clearAll()
        case "⌫":
            backspace()
        case "+/-":
            toggleSign()
        case "%":
            percent()
        case "+":
            applyOperator(.add)
        case "−":
            applyOperator(.subtract)
        case "×":
            applyOperator(.multiply)
        case "÷":
            applyOperator(.divide)
        case "=":
            equals()
        case "MC":
            memoryClear()
        case "MR":
            memoryRecall()
        case "M+":
            memoryAdd()
        case "M−":
            memorySubtract()
        default:
            break
        }
    }

    private func inputDigit(_ digit: String) {
        if isError {
            clearAll()
        }

        if !isEnteringNumber {
            display = digit
            isEnteringNumber = true
            hasDecimal = false
            return
        }

        if display == "0" && !hasDecimal {
            display = digit
        } else {
            display.append(digit)
        }
    }

    private func inputDecimal() {
        if isError {
            clearAll()
        }

        if !isEnteringNumber {
            display = "0."
            isEnteringNumber = true
            hasDecimal = true
            return
        }

        guard !hasDecimal else { return }
        display.append(".")
        hasDecimal = true
    }

    private func applyOperator(_ op: CalculatorOperator) {
        guard !isError else { return }

        let current = currentValue

        if let pending = pendingOperator, let stored = storedValue, isEnteringNumber {
            // Chained operation: evaluate pending, then continue
            switch CalculatorEngine.apply(stored, current, op: pending) {
            case .success(let result):
                storedValue = result
                display = format(result)
                // Update expression tracking for chained operations
                expressionLHS = format(result)
            case .failure:
                setError()
                return
            }
        } else {
            // Starting a new expression (either fresh or after equals)
            storedValue = current
            expressionLHS = display
        }

        pendingOperator = op
        expressionOperator = op
        isEnteringNumber = false
        hasDecimal = false
    }

    private func equals() {
        guard !isError else { return }
        guard let pending = pendingOperator else { return }

        let lhs = storedValue ?? currentValue
        let rhs = currentValue
        let rhsString = display

        switch CalculatorEngine.apply(lhs, rhs, op: pending) {
        case .success(let result):
            let resultString = format(result)
            
            // Record history entry
            if let lhsString = expressionLHS, let op = expressionOperator {
                let expression = "\(lhsString) \(operatorSymbol(op)) \(rhsString)"
                let entry = HistoryEntry(expression: expression, result: resultString)
                history.append(entry)
            }
            
            display = resultString
            storedValue = result
            pendingOperator = nil
            expressionLHS = nil
            expressionOperator = nil
            isEnteringNumber = false
            hasDecimal = display.contains(".")
        case .failure:
            setError()
        }
    }

    private func percent() {
        if isError {
            clearAll()
        }

        let value = currentValue / 100
        display = format(value)
        isEnteringNumber = true
        hasDecimal = display.contains(".")
    }

    private func toggleSign() {
        guard !isError else { return }
        guard display != "0" else { return }

        if display.hasPrefix("-") {
            display.removeFirst()
        } else {
            display = "-" + display
        }
    }

    private func backspace() {
        guard !isError else { return }
        // If the user hits backspace before entering any digits, treat it as a no-op.
        guard isEnteringNumber else { return }

        display.removeLast()
        if display.isEmpty || display == "-" {
            display = "0"
            isEnteringNumber = false
            hasDecimal = false
        } else {
            hasDecimal = display.contains(".")
        }
    }

    private func clearAll() {
        display = "0"
        storedValue = nil
        pendingOperator = nil
        expressionLHS = nil
        expressionOperator = nil
        isEnteringNumber = false
        hasDecimal = false
        isError = false
    }
    
    /// Clears the calculation history
    func clearHistory() {
        history.removeAll()
    }
    
    /// Loads a result from history into the display
    func loadFromHistory(_ result: String) {
        display = result
        storedValue = Double(result)
        pendingOperator = nil
        expressionLHS = nil
        expressionOperator = nil
        isEnteringNumber = false
        hasDecimal = result.contains(".")
        isError = false
    }
    
    // MARK: - Memory Functions
    
    /// Clears the memory (MC)
    private func memoryClear() {
        memoryValue = 0
        hasMemory = false
    }
    
    /// Recalls memory value to display (MR)
    private func memoryRecall() {
        display = format(memoryValue)
        isEnteringNumber = false
        hasDecimal = display.contains(".")
    }
    
    /// Adds current display value to memory (M+)
    private func memoryAdd() {
        memoryValue += currentValue
        hasMemory = true
        isEnteringNumber = false
    }
    
    /// Subtracts current display value from memory (M−)
    private func memorySubtract() {
        memoryValue -= currentValue
        hasMemory = true
        isEnteringNumber = false
    }
    
    /// Returns the display symbol for an operator
    private func operatorSymbol(_ op: CalculatorOperator) -> String {
        switch op {
        case .add: return "+"
        case .subtract: return "−"
        case .multiply: return "×"
        case .divide: return "÷"
        }
    }

    private var currentValue: Double {
        Double(display) ?? 0
    }

    private func setError() {
        display = "Error"
        storedValue = nil
        pendingOperator = nil
        isEnteringNumber = false
        hasDecimal = false
        isError = true
    }

    private func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite {
            setError()
            return "Error"
        }

        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 10
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }
    
    // MARK: - AI Integration
    
    @Published private(set) var aiExplanation: String?
    @Published private(set) var isProcessingAI = false
    @Published private(set) var aiError: String?
    
    private let aiService = AIBridgeService.shared
    
    /// Process a natural language math query using Ollama
    func processNaturalLanguage(_ query: String) async {
        guard !query.isEmpty else { return }
        
        isProcessingAI = true
        aiError = nil
        aiExplanation = nil
        
        do {
            let response = try await aiService.calculate(query: query)
            
            if response.success, let result = response.result {
                display = format(result)
                hasDecimal = display.contains(".")
                isEnteringNumber = false
                aiExplanation = response.explanation
                
                // Add to history if we have an expression
                if let expression = response.expression {
                    history.insert(
                        HistoryEntry(
                            expression: expression,
                            result: format(result)
                        ),
                        at: 0
                    )
                }
            } else if let error = response.error {
                aiError = error
            }
        } catch {
            aiError = error.localizedDescription
        }
        
        isProcessingAI = false
    }
    
    /// Request an explanation for the current display value
    func requestExplanation() async {
        guard let lastEntry = history.first else {
            aiExplanation = "No calculation to explain"
            return
        }
        
        isProcessingAI = true
        
        let resultValue = Double(lastEntry.result) ?? 0
        
        do {
            let explanation = try await aiService.explain(
                expression: lastEntry.expression,
                result: resultValue
            )
            aiExplanation = explanation
        } catch {
            aiError = error.localizedDescription
        }
        
        isProcessingAI = false
    }
    
    /// Check if AI bridge is available
    func checkAIAvailability() async {
        await aiService.checkHealth()
    }
    
    var isAIAvailable: Bool {
        aiService.isAvailable
    }
    
    func clearAIState() {
        aiExplanation = nil
        aiError = nil
    }
}

