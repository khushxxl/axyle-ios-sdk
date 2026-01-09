//
//  App.swift
//  SwiftAnalyticsTestApp
//
//  Main app entry point
//

import SwiftUI
import SwiftAnalytics

@main
struct SwiftAnalyticsTestApp: App {
    @StateObject private var viewModel = AnalyticsViewModel()
    
    init() {
        // Initialize the SDK when app launches
        Task {
            do {
                try await SwiftAnalytics.shared.initialize(apiKey: "test-api-key-123")
            } catch {
                print("Failed to initialize SwiftAnalytics: \(error.localizedDescription)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}

