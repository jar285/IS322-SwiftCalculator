//
//  HistoryEntry.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/5/26.
//

import Foundation

/// Represents a single calculation history entry.
///
/// Each entry captures the expression that was evaluated,
/// the result, and when the calculation occurred.
struct HistoryEntry: Identifiable, Equatable {
    let id: UUID
    let expression: String  // e.g., "5 + 3"
    let result: String      // e.g., "8"
    let timestamp: Date
    
    init(expression: String, result: String, timestamp: Date = Date()) {
        self.id = UUID()
        self.expression = expression
        self.result = result
        self.timestamp = timestamp
    }
}
