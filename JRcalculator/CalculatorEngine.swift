//
//  CalculatorEngine.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/4/26.
//

import Foundation

enum CalculatorOperator {
    case add
    case subtract
    case multiply
    case divide
}

struct CalculatorEngine {
    static func apply(_ lhs: Double, _ rhs: Double, op: CalculatorOperator) -> Result<Double, CalculatorEngineError> {
        switch op {
        case .add:
            return .success(lhs + rhs)
        case .subtract:
            return .success(lhs - rhs)
        case .multiply:
            return .success(lhs * rhs)
        case .divide:
            guard rhs != 0 else {
                return .failure(.divisionByZero)
            }
            return .success(lhs / rhs)
        }
    }
}

enum CalculatorEngineError: Error {
    case divisionByZero
}
