// Models/Transaction.swift
// 🗂 Model Layer — Pure data structures. No UI logic here.
// This follows the MVVM pattern: Model = data, View = UI, ViewModel = logic

import Foundation

// Identifiable: lets SwiftUI loop over lists of transactions
// Codable: lets us save/load from JSON (UserDefaults or files)
struct Transaction: Identifiable, Codable {
    
    let id: UUID              // Unique ID — SwiftUI needs this to track list items
    var title: String         // e.g. "Groceries"
    var amount: Double        // e.g. 45.99
    var category: Category    // e.g. .food
    var type: TransactionType // .income or .expense
    var date: Date            // When it happened
    var note: String          // Optional note
    
    // Memberwise init with sensible defaults
    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        category: Category,
        type: TransactionType,
        date: Date = Date(),
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.category = category
        self.type = type
        self.date = date
        self.note = note
    }
}

// MARK: - Transaction Type
// An enum is a type with a fixed set of values — perfect for "income vs expense"
enum TransactionType: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
}

// MARK: - Category
// CaseIterable lets us write Category.allCases to get all options
enum Category: String, Codable, CaseIterable {
    case food       = "Food & Dining"
    case transport  = "Transport"
    case housing    = "Housing"
    case health     = "Health"
    case shopping   = "Shopping"
    case entertainment = "Entertainment"
    case salary     = "Salary"
    case freelance  = "Freelance"
    case other      = "Other"
    
    // A computed property returns a value based on self — no stored state
    var icon: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .housing:       return "house.fill"
        case .health:        return "heart.fill"
        case .shopping:      return "bag.fill"
        case .entertainment: return "tv.fill"
        case .salary:        return "briefcase.fill"
        case .freelance:     return "laptopcomputer"
        case .other:         return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .food:          return "#FF6B6B"
        case .transport:     return "#4ECDC4"
        case .housing:       return "#45B7D1"
        case .health:        return "#96CEB4"
        case .shopping:      return "#FFEAA7"
        case .entertainment: return "#DDA0DD"
        case .salary:        return "#98FB98"
        case .freelance:     return "#87CEEB"
        case .other:         return "#D3D3D3"
        }
    }
}

// MARK: - Currency Rate Model
// This maps directly to what the Exchange Rate API returns as JSON
// When you decode JSON, Swift matches property names to JSON keys
struct ExchangeRates: Codable {
    let base: String              // e.g. "USD"
    let rates: [String: Double]   // e.g. ["EUR": 0.92, "GBP": 0.79, ...]
}

// MARK: - Sample Data (great for testing & SwiftUI Previews)
extension Transaction {
    static let sampleData: [Transaction] = [
        Transaction(title: "Monthly Salary",  amount: 5000, category: .salary,        type: .income,  date: Date()),
        Transaction(title: "Groceries",       amount: 120,  category: .food,          type: .expense, date: Date()),
        Transaction(title: "Netflix",         amount: 15,   category: .entertainment, type: .expense, date: Date()),
        Transaction(title: "Freelance Work",  amount: 800,  category: .freelance,     type: .income,  date: Date()),
        Transaction(title: "Gym Membership",  amount: 50,   category: .health,        type: .expense, date: Date()),
        Transaction(title: "Uber",            amount: 22,   category: .transport,     type: .expense, date: Date()),
    ]
}
