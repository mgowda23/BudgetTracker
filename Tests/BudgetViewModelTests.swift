// Tests/BudgetViewModelTests.swift
// ✅ Unit Tests — shows employers you understand testable architecture
// Run with: Cmd+U in Xcode

import XCTest
@testable import BudgetApp // @testable lets tests access internal types

// XCTestCase is the base class for all test classes
@MainActor
final class BudgetViewModelTests: XCTestCase {
    
    // 'sut' = System Under Test — common naming convention
    var sut: BudgetViewModel!
    
    // setUp runs BEFORE each test — fresh state every time
    override func setUp() {
        super.setUp()
        // Inject mock service so tests never hit the real network
        sut = BudgetViewModel(currencyService: MockCurrencyService())
    }
    
    // tearDown runs AFTER each test — cleanup
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    // Test naming: test_methodName_condition_expectedResult
    func test_totalIncome_withSampleData_isCorrect() {
        // Arrange
        sut.transactions = [
            Transaction(title: "Salary",   amount: 3000, category: .salary,   type: .income),
            Transaction(title: "Freelance",amount: 500,  category: .freelance, type: .income),
            Transaction(title: "Coffee",   amount: 5,    category: .food,      type: .expense)
        ]
        
        // Act
        let income = sut.totalIncome
        
        // Assert — XCTAssertEqual checks two values are equal
        XCTAssertEqual(income, 3500, "Total income should be 3000 + 500 = 3500")
    }
    
    func test_totalExpenses_withSampleData_isCorrect() {
        sut.transactions = [
            Transaction(title: "Rent",    amount: 1200, category: .housing,  type: .expense),
            Transaction(title: "Uber",    amount: 25,   category: .transport, type: .expense),
            Transaction(title: "Salary",  amount: 5000, category: .salary,   type: .income)
        ]
        
        XCTAssertEqual(sut.totalExpenses, 1225)
    }
    
    func test_balance_isIncomeminusExpenses() {
        sut.transactions = [
            Transaction(title: "Salary", amount: 4000, category: .salary, type: .income),
            Transaction(title: "Rent",   amount: 1000, category: .housing, type: .expense)
        ]
        
        XCTAssertEqual(sut.balance, 3000)
    }
    
    func test_addTransaction_increasesCount() {
        let initial = sut.transactions.count
        let newTransaction = Transaction(title: "Test", amount: 99, category: .other, type: .expense)
        
        sut.addTransaction(newTransaction)
        
        XCTAssertEqual(sut.transactions.count, initial + 1)
    }
    
    func test_fetchRates_withMockService_setsExchangeRates() async {
        // async test — must be 'async' to use await
        await sut.fetchExchangeRates() // This will call MockCurrencyService
        
        // Wait a bit for the Task inside fetchExchangeRates to complete
        try? await Task.sleep(nanoseconds: 800_000_000)
        
        XCTAssertNotNil(sut.exchangeRates, "Exchange rates should be set after fetch")
        XCTAssertFalse(sut.isLoadingRates, "Loading should be false after fetch")
    }
    
    func test_convert_withKnownRate_returnsCorrectAmount() {
        // Simulate EUR rate = 0.92
        sut.exchangeRates = ExchangeRates(base: "USD", rates: ["EUR": 0.92])
        sut.selectedCurrency = "EUR"
        
        let converted = sut.convert(100)
        
        XCTAssertEqual(converted, 92.0, accuracy: 0.001)
    }
}
