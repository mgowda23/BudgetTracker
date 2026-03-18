// Views/AddTransactionView.swift
// ➕ Add Transaction Form — demonstrates Form, Picker, DatePicker, @State bindings

import SwiftUI

struct AddTransactionView: View {
    
    @EnvironmentObject var viewModel: BudgetViewModel
    
    // @Environment lets us dismiss the sheet programmatically
    @Environment(\.dismiss) private var dismiss
    
    // @State is local view state — only this view owns and modifies it
    // The $ prefix creates a two-way binding (view reads AND writes the value)
    @State private var title: String = ""
    @State private var amountText: String = ""
    @State private var selectedCategory: Category = .food
    @State private var selectedType: TransactionType = .expense
    @State private var date: Date = Date()
    @State private var note: String = ""
    @State private var showValidationError = false
    
    // Validation: amount must be a valid positive number
    var isValid: Bool {
        !title.isEmpty && (Double(amountText) ?? 0) > 0
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                // MARK: - Type Picker (Income/Expense)
                Section {
                    Picker("Type", selection: $selectedType) {
                        // CaseIterable lets us loop over all enum cases
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented) // iOS segmented control style
                }
                
                // MARK: - Details
                Section("Details") {
                    TextField("Title (e.g. Groceries)", text: $title)
                    
                    // Keyboard type: decimalPad shows numbers + decimal point only
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                    
                    // Picker with a wheel or menu style
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(Category.allCases, id: \.self) { category in
                            Label(category.rawValue, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                // MARK: - Optional Note
                Section("Note (optional)") {
                    TextField("Add a note...", text: $note, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
                
                // MARK: - Validation Error
                if showValidationError {
                    Section {
                        Label("Please fill in a title and valid amount.", systemImage: "exclamationmark.triangle")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Cancel button
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                // Save button
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTransaction()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid) // Grayed out until form is valid
                }
            }
        }
    }
    
    private func saveTransaction() {
        guard isValid else {
            showValidationError = true
            return
        }
        
        let amount = Double(amountText) ?? 0
        
        let transaction = Transaction(
            title: title,
            amount: amount,
            category: selectedCategory,
            type: selectedType,
            date: date,
            note: note
        )
        
        viewModel.addTransaction(transaction)
        dismiss() // Close the sheet
    }
}

#Preview {
    AddTransactionView()
        .environmentObject(BudgetViewModel())
}
