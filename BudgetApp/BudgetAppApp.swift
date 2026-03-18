// BudgetApp.swift
// 📱 App Entry Point — Every iOS app starts here.
// @main tells Swift "this is where the app launches from"

import SwiftUI

@main
struct BudgetApp: App {
    
    // StateObject keeps this alive for the entire app lifetime
    // Think of it as a "global store" for your app's data
    @StateObject private var budgetViewModel = BudgetViewModel()
    
    var body: some Scene {
        WindowGroup {
            // ContentView is the first screen the user sees
            ContentView()
                // .environmentObject injects the data so ALL child views can access it
                .environmentObject(budgetViewModel)
        }
    }
}
