// Views/TransactionListView.swift
// 📋 Transaction List — Grouped by date with swipe-to-delete

import SwiftUI

struct TransactionListView: View {
    @EnvironmentObject var viewModel: BudgetViewModel
    @State private var searchText = ""
    
    // Filtered transactions based on search input
    // A computed property that re-runs whenever searchText changes
    var filteredGroups: [(key: String, value: [Transaction])] {
        guard !searchText.isEmpty else {
            return viewModel.groupedTransactions
        }
        
        // Filter each group's transactions, then remove empty groups
        return viewModel.groupedTransactions.compactMap { group in
            let filtered = group.value.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
            return filtered.isEmpty ? nil : (group.key, filtered)
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.transactions.isEmpty {
                    // Empty state — good UX practice
                    ContentUnavailableView(
                        "No Transactions",
                        systemImage: "creditcard.fill",
                        description: Text("Tap + to add your first transaction")
                    )
                } else {
                    List {
                        // Loop over grouped sections
                        ForEach(filteredGroups, id: \.key) { group in
                            Section(header: Text(group.key)) {
                                ForEach(group.value) { transaction in
                                    TransactionRowView(transaction: transaction)
                                }
                                // Swipe-to-delete — iOS standard gesture
                                .onDelete { offsets in
                                    viewModel.deleteTransaction(at: offsets, in: group.value)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Transactions")
            .searchable(text: $searchText, prompt: "Search transactions...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showAddTransaction = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.indigo)
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddTransaction) {
                AddTransactionView()
            }
        }
    }
}

// MARK: - Transaction Row (reusable list cell)
struct TransactionRowView: View {
    let transaction: Transaction
    @EnvironmentObject var viewModel: BudgetViewModel
    
    // Color green for income, red for expense
    var amountColor: Color {
        transaction.type == .income ? .green : .red
    }
    
    // + or - sign prefix
    var amountPrefix: String {
        transaction.type == .income ? "+" : "-"
    }
    
    var body: some View {
        HStack(spacing: 14) {
            
            // Category icon circle
            ZStack {
                Circle()
                    .fill(Color(hex: transaction.category.color).opacity(0.2))
                    .frame(width: 44, height: 44)
                Image(systemName: transaction.category.icon)
                    .foregroundColor(Color(hex: transaction.category.color))
                    .font(.system(size: 18))
            }
            
            // Title and category
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(transaction.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Amount
            Text("\(amountPrefix)\(viewModel.formatted(transaction.amount))")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(amountColor)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Color Extension
// SwiftUI's Color doesn't natively support hex strings, so we add it
extension Color {
    init(hex: String) {
        // Strip the '#' if present
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double((int)       & 0xFF) / 255
        
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    TransactionListView()
        .environmentObject(BudgetViewModel())
}
