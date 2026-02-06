//
//  ContentView.swift
//  JRcalculator
//
//  Created by Franklin D. Rosario Abreu on 2/4/26.
//

import SwiftUI

// MARK: - Layout Constants

private enum Layout {
    static let displayFontSize: CGFloat = 64
    static let buttonFontSize: CGFloat = 28
    static let buttonMinHeight: CGFloat = 64
    static let buttonCornerRadius: CGFloat = 16
    static let gridSpacing: CGFloat = 12
    static let stackSpacing: CGFloat = 16
    static let minTopSpacing: CGFloat = 12
    static let bottomPadding: CGFloat = 20
    static let displayMinScaleFactor: CGFloat = 0.4
    static let buttonColumns: Int = 4
    static let historyWidth: CGFloat = 220
    static let historyButtonSize: CGFloat = 24
    static let memoryIndicatorSize: CGFloat = 16
    static let displayPadding: CGFloat = 16
    static let displayCornerRadius: CGFloat = 12
    static let buttonShadowRadius: CGFloat = 2
    static let buttonShadowY: CGFloat = 1
    static let pressedScale: CGFloat = 0.95
}

// MARK: - ContentView

struct ContentView: View {
    @StateObject private var viewModel = CalculatorViewModel()
    @State private var showingHistory = false
    @State private var aiQuery = ""
    @State private var showAIInput = false

    private let buttonRows: [[String]] = [
        ["MC", "MR", "M+", "M−"],
        ["C", "+/-", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "⌫", "="]
    ]

    var body: some View {
        #if os(macOS)
        macOSLayout
        #else
        iOSLayout
        #endif
    }
    
    // MARK: - macOS Layout (Split View)
    
    #if os(macOS)
    private var macOSLayout: some View {
        HStack(spacing: 0) {
            if showingHistory {
                HistoryView(
                    entries: viewModel.history,
                    onSelectEntry: { entry in
                        viewModel.loadFromHistory(entry.result)
                    },
                    onClearHistory: {
                        viewModel.clearHistory()
                    }
                )
                .frame(width: Layout.historyWidth)
                
                Divider()
            }
            
            VStack(spacing: 0) {
                // History toggle bar
                HStack {
                    Button {
                        withAnimation {
                            showingHistory.toggle()
                        }
                    } label: {
                        Image(systemName: showingHistory ? "clock.fill" : "clock")
                            .font(.system(size: Layout.historyButtonSize))
                    }
                    .buttonStyle(.borderless)
                    .help("Toggle History")
                    .accessibilityIdentifier("button_toggleHistory")
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                calculatorView
            }
        }
    }
    #endif
    
    // MARK: - iOS Layout (Sheet)
    
    #if !os(macOS)
    private var iOSLayout: some View {
        NavigationStack {
            calculatorView
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            showingHistory = true
                        } label: {
                            Image(systemName: "clock")
                                .font(.system(size: Layout.historyButtonSize))
                        }
                        .accessibilityIdentifier("button_toggleHistory")
                    }
                }
        }
        .sheet(isPresented: $showingHistory) {
            NavigationStack {
                HistoryView(
                    entries: viewModel.history,
                    onSelectEntry: { entry in
                        viewModel.loadFromHistory(entry.result)
                        showingHistory = false
                    },
                    onClearHistory: {
                        viewModel.clearHistory()
                    }
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            showingHistory = false
                        }
                    }
                }
            }
        }
    }
    #endif
    
    // MARK: - Calculator View
    
    private var calculatorView: some View {
        GeometryReader { geometry in
            VStack(spacing: Layout.stackSpacing) {
                Spacer(minLength: Layout.minTopSpacing)
                
                // AI Input toggle and field
                if showAIInput {
                    aiInputView
                }
                
                displayView
                
                // AI response/explanation
                if let explanation = viewModel.aiExplanation {
                    aiExplanationView(explanation)
                }
                
                if let error = viewModel.aiError {
                    aiErrorView(error)
                }
                
                buttonGrid
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(screenBackground)
        }
        .toolbar {
            #if os(macOS)
            ToolbarItem(placement: .automatic) {
                Button {
                    showAIInput.toggle()
                    viewModel.clearAIState()
                } label: {
                    Image(systemName: showAIInput ? "brain.fill" : "brain")
                        .foregroundColor(showAIInput ? .orange : .primary)
                }
                .help("Toggle AI Input")
                .accessibilityIdentifier("button_toggleAI")
            }
            #endif
        }
        .task {
            await viewModel.checkAIAvailability()
        }
    }
    
    // MARK: - AI Input View
    
    private var aiInputView: some View {
        HStack(spacing: 8) {
            TextField("Ask a math question...", text: $aiQuery)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    submitAIQuery()
                }
                .accessibilityIdentifier("aiQueryField")
            
            Button {
                submitAIQuery()
            } label: {
                if viewModel.isProcessingAI {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
            }
            .disabled(aiQuery.isEmpty || viewModel.isProcessingAI)
            .accessibilityIdentifier("button_submitAI")
        }
        .padding(.horizontal)
    }
    
    private func submitAIQuery() {
        guard !aiQuery.isEmpty else { return }
        let query = aiQuery
        aiQuery = ""
        Task {
            await viewModel.processNaturalLanguage(query)
        }
    }
    
    private func aiExplanationView(_ explanation: String) -> some View {
        HStack {
            Image(systemName: "brain")
                .foregroundColor(.orange)
            Text(explanation)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            Spacer()
            Button {
                viewModel.clearAIState()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .accessibilityIdentifier("aiExplanation")
    }
    
    private func aiErrorView(_ error: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle")
                .foregroundColor(.red)
            Text(error)
                .font(.caption)
                .foregroundColor(.red)
                .lineLimit(2)
            Spacer()
            Button {
                viewModel.clearAIState()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .accessibilityIdentifier("aiError")
    }
    
    // MARK: - Display View
    
    private var displayView: some View {
        VStack(spacing: 4) {
            // Memory indicator
            HStack {
                if viewModel.hasMemory {
                    Text("M")
                        .font(.system(size: Layout.memoryIndicatorSize, weight: .bold))
                        .foregroundColor(.orange)
                        .accessibilityIdentifier("memoryIndicator")
                }
                Spacer()
            }
            .padding(.horizontal)
            .frame(height: Layout.memoryIndicatorSize + 4)
            
            // Main display with background pill
            HStack {
                Spacer()
                Text(viewModel.display)
                    .font(.system(size: Layout.displayFontSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(Layout.displayMinScaleFactor)
                    .foregroundColor(.primary)
                    .padding(.horizontal, Layout.displayPadding)
                    .padding(.vertical, 8)
                    .accessibilityElement()
                    .accessibilityLabel(viewModel.display)
                    .accessibilityIdentifier("display")
            }
            .background(
                RoundedRectangle(cornerRadius: Layout.displayCornerRadius)
                    .fill(displayBackground)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            )
            .padding(.horizontal)
        }
    }
    
    // MARK: - Button Grid
    
    private var buttonGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: Layout.gridSpacing), count: Layout.buttonColumns),
            spacing: Layout.gridSpacing
        ) {
            ForEach(buttonRows, id: \.self) { row in
                ForEach(row, id: \.self) { title in
                    calculatorButton(title: title)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, Layout.bottomPadding)
    }
    
    // MARK: - Calculator Button
    
    private func calculatorButton(title: String) -> some View {
        CalculatorButtonView(
            title: title,
            background: buttonBackground(for: title),
            textColor: buttonTextColor(for: title),
            accessibilityLabel: accessibilityLabel(for: title)
        ) {
            viewModel.handleInput(title)
        }
    }
    
    private func accessibilityLabel(for title: String) -> String {
        switch title {
        case "÷": return "divide"
        case "×": return "multiply"
        case "−": return "minus"
        case "+": return "plus"
        case "=": return "equals"
        case "⌫": return "delete"
        case "+/-": return "toggle sign"
        case "MC": return "memory clear"
        case "MR": return "memory recall"
        case "M+": return "memory add"
        case "M−": return "memory subtract"
        case "C": return "clear"
        case "%": return "percent"
        default: return title
        }
    }

    private func buttonBackground(for title: String) -> Color {
        switch title {
        case "÷", "×", "−", "+", "=":
            return operatorBackground
        case "C", "+/-", "%", "⌫":
            return utilityBackground
        case "MC", "MR", "M+", "M−":
            return memoryBackground
        default:
            return digitBackground
        }
    }

    private func buttonTextColor(for title: String) -> Color {
        switch title {
        case "÷", "×", "−", "+", "=":
            return .white
        default:
            return .primary
        }
    }

    private var screenBackground: Color {
#if os(macOS)
        return Color(nsColor: .windowBackgroundColor)
#else
        return Color(.systemBackground)
#endif
    }

    private var operatorBackground: Color {
#if os(macOS)
        return Color(nsColor: .systemOrange)
#else
        return Color.orange
#endif
    }

    private var utilityBackground: Color {
#if os(macOS)
        return Color(nsColor: .controlBackgroundColor)
#else
        return Color(.secondarySystemBackground)
#endif
    }

    private var digitBackground: Color {
#if os(macOS)
        return Color(nsColor: .controlBackgroundColor)
#else
        return Color(.tertiarySystemBackground)
#endif
    }
    
    private var memoryBackground: Color {
#if os(macOS)
        return Color(nsColor: .systemTeal)
#else
        return Color.teal
#endif
    }
    
    private var displayBackground: Color {
#if os(macOS)
        return Color(nsColor: .textBackgroundColor)
#else
        return Color(.secondarySystemBackground)
#endif
    }
}

// MARK: - Calculator Button with Pressed State

struct CalculatorButtonView: View {
    let title: String
    let background: Color
    let textColor: Color
    let accessibilityLabel: String
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            action()
        }) {
            Text(title)
                .font(.system(size: Layout.buttonFontSize, weight: .medium, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: Layout.buttonMinHeight)
                .foregroundColor(textColor)
                .background(
                    RoundedRectangle(cornerRadius: Layout.buttonCornerRadius)
                        .fill(background)
                        .shadow(color: .black.opacity(0.15), radius: Layout.buttonShadowRadius, x: 0, y: Layout.buttonShadowY)
                )
        }
        .buttonStyle(PressedButtonStyle())
        .accessibilityElement()
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier("button_\(title)")
    }
}

// MARK: - Pressed Button Style

struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Layout.pressedScale : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
