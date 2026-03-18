# 💰 BudgetTracker — iOS Finance App

A personal finance tracker built with **SwiftUI**, **async/await networking**, and the **MVVM architecture pattern**.  
Designed as a portfolio project to demonstrate modern iOS development skills.

---

## Features

- **Dashboard** with balance overview and spending chart (Apple Charts)
- **Transaction List** grouped by date with swipe-to-delete and search
- **Add Transactions** with category, type (income/expense), date, and notes
- **Live Currency Converter** powered by the [Open Exchange Rates API](https://open.er-api.com)
- **Persistent storage** via UserDefaults (transactions survive app restarts)
- **Unit Tests** with mock networking — no real API calls in tests

---

## Architecture: MVVM

```
BudgetApp/
├── Models/
│   └── Transaction.swift       # Data structures (Transaction, Category, ExchangeRates)
├── Views/
│   ├── ContentView.swift        # Root TabView
│   ├── DashboardView.swift      # Balance cards + spending chart
│   ├── TransactionListView.swift # Searchable grouped list
│   ├── AddTransactionView.swift  # Form with validation
│   └── CurrencyView.swift        # Live exchange rates + converter
├── ViewModels/
│   └── BudgetViewModel.swift     # All business logic + state
├── Services/
│   └── CurrencyService.swift     # Networking layer (async/await)
└── Tests/
    └── BudgetViewModelTests.swift # Unit tests with mock service
```

| Layer | Responsibility |
|-------|---------------|
| **Model** | Pure data. No UI, no logic. |
| **ViewModel** | Business logic, state management, API calls |
| **View** | Display only. Reads from ViewModel, never writes data directly |
| **Service** | Isolated networking — easily swappable for mocks in tests |

---

## Tech Stack

| Technology | Usage |
|-----------|-------|
| **SwiftUI** | Declarative UI — all screens |
| **async/await** | Modern concurrency for API calls |
| **Apple Charts** | Spending breakdown donut chart (iOS 16+) |
| **Combine / ObservableObject** | Reactive state management |
| **UserDefaults** | Lightweight local persistence |
| **XCTest** | Unit testing with mock dependencies |

---

## Getting Started

### Requirements
- Xcode 15+
- iOS 17+ target (for Charts and latest SwiftUI APIs)

### Setup
1. Clone or download this project
2. Open `BudgetApp.xcodeproj` in Xcode
3. Select a simulator or your iPhone as target
4. Press **Cmd+R** to run

> **No API key needed.** The app uses [open.er-api.com](https://open.er-api.com) which is free with no authentication.

### Run Tests
Press **Cmd+U** in Xcode — tests use a `MockCurrencyService` so they never hit the real network.

---

## Key iOS Concepts Demonstrated

### 1. MVVM + ObservableObject
```swift
@MainActor
class BudgetViewModel: ObservableObject {
    @Published var transactions: [Transaction] = [] // triggers View re-render
}
```

### 2. async/await Networking
```swift
func fetchRates(base: String) async throws -> ExchangeRates {
    let (data, _) = try await URLSession.shared.data(from: url)
    return try JSONDecoder().decode(ExchangeRates.self, from: data)
}
```

### 3. Protocol + Dependency Injection (for testability)
```swift
protocol CurrencyServiceProtocol { func fetchRates(...) async throws -> ExchangeRates }
class BudgetViewModel {
    init(currencyService: CurrencyServiceProtocol = CurrencyService.shared) { ... }
}
// In tests: BudgetViewModel(currencyService: MockCurrencyService())
```

### 4. SwiftUI State Management
```swift
@State          // Local to one view
@StateObject    // Owned ObservableObject (created here)
@ObservedObject // ObservableObject passed in from outside
@EnvironmentObject // Injected globally, accessible anywhere
@Environment    // System values (\.dismiss, \.colorScheme)
```
---
