// ViewModels/BudgetViewModel.swift
// 🧠 ViewModel Layer — All business logic. Views just display what this tells them.
// ObservableObject + @Published = SwiftUI's reactive data system
// When a @Published property changes, any View using it automatically re-renders

import Foundation
import Combine // Apple's reactive framework — needed for ObservableObject

// @MainActor ensures all UI updates happen on the main thread
// (UI updates from background threads cause crashes)
@MainActor
class BudgetViewModel: ObservableObject {
    
    // MARK: - @Published Properties
    // Every @Published var triggers a View re-render when it changes
    
    @Published var transactions: [Transaction] = []
    @Published var exchangeRates: ExchangeRates?
    @Published var selectedCurrency: String = "USD"
    @Published var isLoadingRates: Bool = false
    @Published var ratesErrorMessage: String?
    @Published var showAddTransaction: Bool = false
    
    // Supported currencies to show in picker
    let availableCurrencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD", "CHF"]
    
    // Dependency injection — pass the service in, don't create it inside
    // This makes the ViewModel testable with a MockCurrencyService
    private let currencyService: CurrencyServiceProtocol
    private let storageKey = "saved_transactions"
    
    init(currencyService: CurrencyServiceProtocol = CurrencyService.shared) {
        self.currencyService = currencyService
        loadTransactions()
    }
    
    // MARK: - Computed Properties
    // Computed = calculated on-the-fly from other data, no stored value
    
    var totalIncome: Double {
        transactions
            .filter { $0.type == .income }   // Keep only income transactions
            .reduce(0) { $0 + $1.amount }    // Sum them all up
    }
    
    var totalExpenses: Double {
        transactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }
    
    var balance: Double {
        totalIncome - totalExpenses
    }
    
    // The current exchange rate for the selected currency vs USD
    var currentRate: Double {
        exchangeRates?.rates[selectedCurrency] ?? 1.0
    }
    
    // Convert a USD amount to selected currency
    func convert(_ amount: Double) -> Double {
        amount * currentRate
    }
    
    // Format a number as currency string  e.g. "$1,234.56"
    func formatted(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = selectedCurrency
        // Fallback to plain number if formatter fails
        return formatter.string(from: NSNumber(value: convert(amount))) ?? "\(amount)"
    }
    
    // Group transactions by date for the list UI
    var groupedTransactions: [(key: String, value: [Transaction])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        
        // Dictionary(grouping:by:) splits an array into groups
        let grouped = Dictionary(grouping: transactions) { transaction in
            formatter.string(from: transaction.date)
        }
        
        // Sort groups by date, newest first
        return grouped.sorted { a, b in
            guard
                let dateA = formatter.date(from: a.key),
                let dateB = formatter.date(from: b.key)
            else { return false }
            return dateA > dateB
        }
    }
    
    // MARK: - Actions (called by Views)
    
    func addTransaction(_ transaction: Transaction) {
        transactions.insert(transaction, at: 0) // Add to top of list
        saveTransactions()
    }
    
    func deleteTransaction(at offsets: IndexSet, in group: [Transaction]) {
        let idsToDelete = offsets.map { group[$0].id }
        transactions.removeAll { idsToDelete.contains($0.id) }
        saveTransactions()
    }
    
    // MARK: - API Call
    // Task { } creates a new async context — needed when calling async from non-async code
    func fetchExchangeRates() {
        Task {
            isLoadingRates = true
            ratesErrorMessage = nil
            
            do {
                // 'try await' — can throw an error AND takes time to complete
                exchangeRates = try await currencyService.fetchRates(base: "USD")
            } catch {
                // error.localizedDescription gives the human-readable message we defined
                ratesErrorMessage = error.localizedDescription
            }
            
            isLoadingRates = false
        }
    }
    
    // MARK: - Persistence (UserDefaults)
    // UserDefaults is great for small data like settings and transaction lists
    // For large datasets, you'd use Core Data or SwiftData instead
    
    private func saveTransactions() {
        // JSONEncoder converts Swift structs → JSON Data
        if let encoded = try? JSONEncoder().encode(transactions) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadTransactions() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Transaction].self, from: data)
        else {
            // First launch: load sample data so the app isn't empty
            transactions = Transaction.sampleData
            return
        }
        transactions = decoded
    }
}
