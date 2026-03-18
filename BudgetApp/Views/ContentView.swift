// Views/ContentView.swift
// 🏠 Root View — the tab bar container.
// SwiftUI views are structs (value types), not classes — they're lightweight and fast.

import SwiftUI

struct ContentView: View {
    
    // @EnvironmentObject reads the value injected in BudgetApp.swift
    // No need to pass it through every view — it's available anywhere
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        // TabView creates the bottom tab bar navigation
        TabView {
            
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.pie.fill")
                }
            
            TransactionListView()
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet.rectangle")
                }
            
            CurrencyView()
                .tabItem {
                    Label("Currency", systemImage: "globe")
                }
        }
        .accentColor(.indigo) // Tab bar tint color
    }
}

// MARK: - Preview
// #Preview shows this view in Xcode's canvas without running the simulator
#Preview {
    ContentView()
        .environmentObject(BudgetViewModel())
}
