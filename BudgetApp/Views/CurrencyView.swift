// Views/CurrencyView.swift
// 💱 Currency Converter — uses live exchange rate API (async/await networking)

import SwiftUI

struct CurrencyView: View {
    
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        NavigationStack {
            List {
                
                // MARK: - Base Currency Picker
                Section("Base Currency") {
                    Picker("Display currency", selection: $viewModel.selectedCurrency) {
                        ForEach(viewModel.availableCurrencies, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                    .pickerStyle(.menu)
                    // .onChange fires every time selectedCurrency changes
                    .onChange(of: viewModel.selectedCurrency) { _, _ in
                        viewModel.fetchExchangeRates()
                    }
                }
                
                // MARK: - Budget Summary in Selected Currency
                Section("Your Budget (\(viewModel.selectedCurrency))") {
                    CurrencyRow(label: "Total Income",   amount: viewModel.totalIncome,   color: .green)
                    CurrencyRow(label: "Total Expenses", amount: viewModel.totalExpenses, color: .red)
                    CurrencyRow(label: "Net Balance",    amount: viewModel.balance,        color: viewModel.balance >= 0 ? .green : .red)
                }
                
                // MARK: - Live Rate Cards
                Section("Live Exchange Rates (from USD)") {
                    
                    if viewModel.isLoadingRates {
                        // ProgressView = activity spinner
                        HStack {
                            Spacer()
                            ProgressView("Fetching rates...")
                            Spacer()
                        }
                        .padding()
                        
                    } else if let error = viewModel.ratesErrorMessage {
                        // Error state with retry button
                        VStack(alignment: .center, spacing: 12) {
                            Image(systemName: "wifi.exclamationmark")
                                .font(.largeTitle)
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.caption)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                            Button("Retry") {
                                viewModel.fetchExchangeRates()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        
                    } else if let rates = viewModel.exchangeRates {
                        // Success: show rate cards
                        ForEach(viewModel.availableCurrencies, id: \.self) { code in
                            if let rate = rates.rates[code] {
                                RateCardRow(currencyCode: code, rate: rate)
                            }
                        }
                        
                        // Last updated timestamp
                        Text("Rates are updated frequently. Source: open.er-api.com")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Currency")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.fetchExchangeRates()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    // Disable refresh while loading
                    .disabled(viewModel.isLoadingRates)
                }
            }
            // .task runs when the view appears, perfect for initial data load
            // It's lifecycle-aware: it cancels automatically if the view disappears
            .task {
                if viewModel.exchangeRates == nil {
                    viewModel.fetchExchangeRates()
                }
            }
        }
    }
}

// MARK: - Subviews

struct CurrencyRow: View {
    let label: String
    let amount: Double
    let color: Color
    @EnvironmentObject var viewModel: BudgetViewModel
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(viewModel.formatted(amount))
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

struct RateCardRow: View {
    let currencyCode: String
    let rate: Double
    
    // Flag emoji from currency code — clever trick using Unicode
    var flagEmoji: String {
        let flags: [String: String] = [
            "USD": "🇺🇸", "EUR": "🇪🇺", "GBP": "🇬🇧",
            "JPY": "🇯🇵", "CAD": "🇨🇦", "AUD": "🇦🇺", "CHF": "🇨🇭"
        ]
        return flags[currencyCode] ?? "🏳️"
    }
    
    var body: some View {
        HStack {
            Text(flagEmoji)
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(currencyCode)
                    .fontWeight(.medium)
                Text(currencyName(for: currencyCode))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(String(format: "%.4f", rate))
                .fontWeight(.semibold)
                .foregroundColor(.indigo)
        }
    }
    
    private func currencyName(for code: String) -> String {
        let names: [String: String] = [
            "USD": "US Dollar",   "EUR": "Euro",
            "GBP": "British Pound", "JPY": "Japanese Yen",
            "CAD": "Canadian Dollar", "AUD": "Australian Dollar",
            "CHF": "Swiss Franc"
        ]
        return names[code] ?? code
    }
}

#Preview {
    CurrencyView()
        .environmentObject(BudgetViewModel())
}
