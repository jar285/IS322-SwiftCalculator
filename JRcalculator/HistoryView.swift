//
//  HistoryView.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/5/26.
//

import SwiftUI

// MARK: - Layout Constants

private enum HistoryLayout {
    static let entrySpacing: CGFloat = 8
    static let expressionFontSize: CGFloat = 14
    static let resultFontSize: CGFloat = 18
    static let rowPadding: CGFloat = 12
    static let cornerRadius: CGFloat = 8
    static let emptyStateFontSize: CGFloat = 16
}

// MARK: - HistoryView

/// Displays a scrollable list of calculation history entries.
struct HistoryView: View {
    let entries: [HistoryEntry]
    var onSelectEntry: ((HistoryEntry) -> Void)?
    var onClearHistory: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            if entries.isEmpty {
                emptyStateView
            } else {
                historyList
            }
        }
        .accessibilityIdentifier("historyView")
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Text("History")
                .font(.headline)
            Spacer()
            if !entries.isEmpty {
                Button("Clear") {
                    onClearHistory?()
                }
                .font(.subheadline)
                .accessibilityIdentifier("button_clearHistory")
            }
        }
        .padding()
        .background(headerBackground)
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack {
            Spacer()
            Text("No calculations yet")
                .font(.system(size: HistoryLayout.emptyStateFontSize))
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - History List
    
    private var historyList: some View {
        ScrollView {
            LazyVStack(spacing: HistoryLayout.entrySpacing) {
                // Show most recent at top
                ForEach(entries.reversed()) { entry in
                    historyRow(entry: entry)
                }
            }
            .padding()
        }
    }
    
    // MARK: - History Row
    
    private func historyRow(entry: HistoryEntry) -> some View {
        Button {
            onSelectEntry?(entry)
        } label: {
            VStack(alignment: .trailing, spacing: 4) {
                Text(entry.expression)
                    .font(.system(size: HistoryLayout.expressionFontSize, design: .rounded))
                    .foregroundColor(.secondary)
                
                Text("= \(entry.result)")
                    .font(.system(size: HistoryLayout.resultFontSize, weight: .medium, design: .rounded))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(HistoryLayout.rowPadding)
            .background(rowBackground)
            .cornerRadius(HistoryLayout.cornerRadius)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.expression) equals \(entry.result)")
        .accessibilityIdentifier("historyEntry_\(entry.id.uuidString)")
    }
    
    // MARK: - Platform Colors
    
    private var headerBackground: Color {
        #if os(macOS)
        Color(nsColor: .controlBackgroundColor)
        #else
        Color(.secondarySystemBackground)
        #endif
    }
    
    private var rowBackground: Color {
        #if os(macOS)
        Color(nsColor: .controlBackgroundColor).opacity(0.5)
        #else
        Color(.tertiarySystemBackground)
        #endif
    }
}

// MARK: - Preview

#Preview {
    HistoryView(
        entries: [
            HistoryEntry(expression: "5 + 3", result: "8"),
            HistoryEntry(expression: "10 × 4", result: "40"),
            HistoryEntry(expression: "100 ÷ 5", result: "20")
        ],
        onSelectEntry: { _ in },
        onClearHistory: { }
    )
    .frame(width: 250, height: 400)
}
