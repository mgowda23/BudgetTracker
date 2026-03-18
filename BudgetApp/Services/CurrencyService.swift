// Services/CurrencyService.swift
// 🌐 Network Layer — All API calls live here, separated from UI logic.
// Using async/await — Apple's modern way to handle asynchronous work without "callback hell"

import Foundation

// A protocol defines a "contract" — any type conforming to it MUST have these methods
// This makes it easy to swap real networking for mock data in tests
protocol CurrencyServiceProtocol {
    func fetchRates(base: String) async throws -> ExchangeRates
}

// 'actor' is like a class but thread-safe — important for networking code
// It prevents data races (two threads reading/writing at the same time)
actor CurrencyService: CurrencyServiceProtocol {
    
    // Singleton pattern: one shared instance used across the app
    static let shared = CurrencyService()
    private init() {}
    
    // The free API endpoint — no key required for basic use
    private let baseURL = "https://open.er-api.com/v6/latest"
    
    // 'async' means this function can be suspended (paused) while waiting
    // 'throws' means it can fail and callers must handle the error
    func fetchRates(base: String = "USD") async throws -> ExchangeRates {
        
        // Build the URL — guard let safely unwraps the optional URL
        guard let url = URL(string: "\(baseURL)/\(base)") else {
            throw CurrencyError.invalidURL
        }
        
        // URLSession.shared.data suspends here while waiting for the network
        // The 'try await' pair = "this can fail AND takes time"
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Cast the URLResponse to HTTPURLResponse to check status code
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CurrencyError.badResponse
        }
        
        // JSONDecoder maps JSON keys → Swift struct properties
        // If the JSON doesn't match, it throws an error automatically
        let rates = try JSONDecoder().decode(ExchangeRates.self, from: data)
        return rates
    }
}

// MARK: - Custom Errors
// Good error handling makes debugging much easier
// LocalizedError lets the errors show human-readable messages
enum CurrencyError: LocalizedError {
    case invalidURL
    case badResponse
    case decodingFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:      return "Invalid URL — check the API endpoint."
        case .badResponse:     return "Server returned an error. Try again later."
        case .decodingFailed:  return "Couldn't parse the response. The API format may have changed."
        }
    }
}

// MARK: - Mock Service (for Previews & Unit Tests)
// When running SwiftUI Previews, we don't want real network calls
struct MockCurrencyService: CurrencyServiceProtocol {
    func fetchRates(base: String) async throws -> ExchangeRates {
        // Simulate a short network delay
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        return ExchangeRates(
            base: base,
            rates: ["EUR": 0.92, "GBP": 0.79, "JPY": 149.5, "CAD": 1.36, "AUD": 1.53]
        )
    }
}
