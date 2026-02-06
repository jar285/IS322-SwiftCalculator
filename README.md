# JRcalculator

A native SwiftUI calculator app for **macOS** and **iOS** built with Test-Driven Development (TDD).

![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20iOS-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

### Core Calculator
- Basic arithmetic operations: `+`, `−`, `×`, `÷`
- Decimal support with proper handling
- Percentage conversion
- Sign toggle (`+/-`)
- Backspace for corrections
- Clear (`C`) to reset

### Memory Functions
- **MC** — Memory Clear
- **MR** — Memory Recall
- **M+** — Memory Add
- **M−** — Memory Subtract
- Visual "M" indicator when memory is stored

### Calculation History
- In-memory history of all calculations
- Tap any history entry to load the result
- Clear history button
- macOS: Sidebar panel | iOS: Sheet modal

### UI/UX Polish
- Button press animations with spring effect
- Soft shadows for depth
- Display pill with contrast background
- VoiceOver accessibility labels for all buttons
- Responsive layout for all screen sizes

## Requirements

- macOS 14.0+ / iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/JRcalculator.git
   ```

2. Open in Xcode:
   ```bash
   cd JRcalculator
   open JRcalculator.xcodeproj
   ```

3. Build and run (`⌘R`)

## Testing

The project follows TDD practices with comprehensive test coverage:

```bash
# Run all unit tests
xcodebuild test -project JRcalculator.xcodeproj -scheme JRcalculator -destination 'platform=macOS'

# Run E2E tests
xcodebuild test -project JRcalculator.xcodeproj -scheme JRcalculator -destination 'platform=macOS' -only-testing:JRcalculatorUITests
```

### Test Coverage
- **38+ Unit Tests** — Engine, ViewModel, Memory functions
- **15+ E2E Tests** — Full user flow validation

## Project Structure

```
JRcalculator/
├── JRcalculator/
│   ├── CalculatorEngine.swift      # Math operations
│   ├── CalculatorViewModel.swift   # Business logic
│   ├── ContentView.swift           # Main UI
│   ├── HistoryView.swift           # History panel
│   └── HistoryEntry.swift          # History data model
├── JRcalculatorTests/
│   ├── CalculatorEngineTests.swift
│   └── CalculatorViewModelSwiftTests.swift
├── JRcalculatorUITests/
│   └── CalculatorE2ETests.swift
└── sprints/                        # Sprint documentation
    └── active/
        ├── 01-sprint-core.md
        ├── 02-sprint-edge-ux.md
        ├── 03-sprint-history.md
        ├── 04-sprint-memory.md
        └── 05-sprint-ui-ux.md
```

## Development Sprints

| Sprint | Description | Status |
|--------|-------------|--------|
| 01 | Core Calculator + Tests | ✅ Complete |
| 02 | Edge Cases + UX Consistency | ✅ Complete |
| 03 | History (In-Memory) | ✅ Complete |
| 04 | Memory Functions | ✅ Complete |
| 05 | UI/UX Improvements | ✅ Complete |

## License

MIT License — see [LICENSE](LICENSE) for details.

## Author

Franklin D. Rosario Abreu
