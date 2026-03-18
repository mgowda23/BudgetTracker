// Views/DashboardView.swift
// 📊 Dashboard — Summary cards + spending breakdown by category

import SwiftUI
import Charts // Apple's native charting framework (iOS 16+)

struct DashboardView: View {
    
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        // NavigationStack enables navigation push/pop and the title bar
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // 1. Balance Card
                    BalanceCardView()
                    
                    // 2. Income vs Expense Cards (side by side)
                    HStack(spacing: 16) {
                        SummaryCardView(
                            title: "Income",
                            amount: viewModel.totalIncome,
                            icon: "arrow.down.circle.fill",
                            color: .green
                        )
                        SummaryCardView(
                            title: "Expenses",
                            amount: viewModel.totalExpenses,
                            icon: "arrow.up.circle.fill",
                            color: .red
                        )
                    }
                    .padding(.horizontal)
                    
                    // 3. Spending Chart
                    SpendingChartView()
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle("Budget Tracker")
            .toolbar {
                // + button in the top-right corner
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
            // .sheet presents a modal card from the bottom
            .sheet(isPresented: $viewModel.showAddTransaction) {
                AddTransactionView()
            }
        }
    }
}

// MARK: - Balance Card
struct BalanceCardView: View {
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Current Balance")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            Text(viewModel.formatted(viewModel.balance))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text("in \(viewModel.selectedCurrency)")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        // Linear gradient background — a modern card look
        .background(
            LinearGradient(
                colors: [.indigo, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: .indigo.opacity(0.4), radius: 12, x: 0, y: 6)
        .padding(.horizontal)
    }
}

// MARK: - Summary Card (reusable)
// Making small, reusable views is a core SwiftUI best practice
struct SummaryCardView: View {
    let title: String
    let amount: Double
    let icon: String
    let color: Color
    
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Text(viewModel.formatted(amount))
                .font(.title3)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Spending Chart
struct SpendingChartView: View {
    @EnvironmentObject var viewModel: BudgetViewModel
    
    // Compute spending per category
    var categoryTotals: [(category: Category, total: Double)] {
        // Group expense transactions by category
        let expenses = viewModel.transactions.filter { $0.type == .expense }
        
        return Category.allCases.compactMap { category in
            let total = expenses
                .filter { $0.category == category }
                .reduce(0) { $0 + $1.amount }
            
            // Only include categories with actual spending
            return total > 0 ? (category, total) : nil
        }
        .sorted { $0.total > $1.total } // Highest spending first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Breakdown")
                .font(.headline)
                .padding(.horizontal)
            
            if categoryTotals.isEmpty {
                Text("No expenses yet. Add a transaction!")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                // Apple Charts — declarative chart building, similar to SwiftUI views
                Chart(categoryTotals, id: \.category) { item in
                    SectorMark(
                        angle: .value("Amount", item.total),
                        innerRadius: .ratio(0.5), // Donut hole
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", item.category.rawValue))
                    .cornerRadius(4)
                }
                .frame(height: 220)
                .padding(.horizontal)
                
                // Legend
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(categoryTotals, id: \.category) { item in
                        HStack(spacing: 8) {
                            Image(systemName: item.category.icon)
                                .font(.caption)
                            Text(item.category.rawValue)
                                .font(.caption)
                            Spacer()
                            Text(viewModel.formatted(item.total))
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

#Preview {
    DashboardView()
        .environmentObject(BudgetViewModel())
}
