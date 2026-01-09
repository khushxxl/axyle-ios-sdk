//
//  AnalyticsViewModel.swift
//  SwiftAnalyticsTestApp
//
//  View model for managing analytics state and actions
//

import SwiftUI
import SwiftAnalytics

class AnalyticsViewModel: ObservableObject {
    @Published var isInitialized = false
    @Published var isOptedOut = false
    @Published var queueSize = 0
    @Published var eventLog: [LoggedEvent] = []
    
    init() {
        checkInitializationStatus()
        checkOptOutStatus()
        updateQueueSize()
        
        // Check status periodically
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.checkInitializationStatus()
            self?.updateQueueSize()
        }
    }
    
    private func checkInitializationStatus() {
        // Since we can't directly check if SDK is initialized,
        // we'll assume it's initialized after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isInitialized = true
        }
    }
    
    private func checkOptOutStatus() {
        // Check opt-out status from UserDefaults directly
        // Note: Storage is internal, so we access UserDefaults directly
        let optedOut = UserDefaults.standard.bool(forKey: "swift_analytics_opt_out")
        DispatchQueue.main.async {
            self.isOptedOut = optedOut
        }
    }
    
    private func updateQueueSize() {
        // Get queue size from UserDefaults
        // Note: Storage is internal, so we access UserDefaults directly
        // We'll just check if data exists and estimate size
        if let data = UserDefaults.standard.data(forKey: "swift_analytics_events_queue") {
            // Try to decode to get count, but if it fails, estimate from data size
            if let events = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) {
                DispatchQueue.main.async {
                    self.queueSize = events.count
                }
            } else {
                // Fallback: estimate based on data size (rough approximation)
                let estimatedCount = max(0, data.count / 500) // ~500 bytes per event
                DispatchQueue.main.async {
                    self.queueSize = estimatedCount
                }
            }
        } else {
            DispatchQueue.main.async {
                self.queueSize = 0
            }
        }
    }
    
    private func logEvent(_ name: String, properties: EventProperties = [:]) {
        let event = LoggedEvent(
            id: UUID().uuidString,
            name: name,
            properties: formatProperties(properties),
            timestamp: formatTimestamp(Date())
        )
        
        DispatchQueue.main.async {
            self.eventLog.append(event)
            // Keep only last 50 events
            if self.eventLog.count > 50 {
                self.eventLog.removeFirst()
            }
        }
    }
    
    private func formatProperties(_ properties: EventProperties) -> String {
        guard !properties.isEmpty else { return "" }
        let pairs = properties.map { "\($0.key): \($0.value)" }
        return pairs.joined(separator: ", ")
    }
    
    private func formatTimestamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
    
    // MARK: - Public Methods
    
    func trackSimpleEvent() {
        Task {
            await SwiftAnalytics.shared.track("Simple Event Test")
            logEvent("Simple Event Test")
        }
    }
    
    func trackEventWithProperties() {
        Task {
            let properties: EventProperties = [
                "button": "Test Button",
                "screen": "Main",
                "category": "Testing",
                "value": 42
            ]
            await SwiftAnalytics.shared.track("Event With Properties", properties: properties)
            logEvent("Event With Properties", properties: properties)
        }
    }
    
    func trackPurchaseEvent() {
        Task {
            let properties: EventProperties = [
                "amount": 29.99,
                "currency": "USD",
                "productId": "test-product-123",
                "productName": "Test Product"
            ]
            await SwiftAnalytics.shared.track("Purchase Completed", properties: properties)
            logEvent("Purchase Completed", properties: properties)
        }
    }
    
    func identifyUser() {
        Task {
            let userId = "test-user-\(Int.random(in: 1000...9999))"
            let traits: UserTraits = [
                "email": "test@example.com",
                "plan": "premium",
                "signupDate": "2024-01-01"
            ]
            await SwiftAnalytics.shared.identify(userId, traits: traits)
            logEvent("User Identified", properties: ["userId": userId])
        }
    }
    
    func resetUser() {
        Task {
            await SwiftAnalytics.shared.reset()
            logEvent("User Reset")
        }
    }
    
    func toggleOptOut(_ optedOut: Bool) {
        Task {
            if optedOut {
                await SwiftAnalytics.shared.optOut()
                logEvent("User Opted Out")
            } else {
                await SwiftAnalytics.shared.optIn()
                logEvent("User Opted In")
            }
            
            await MainActor.run {
                self.isOptedOut = optedOut
            }
        }
    }
    
    func deleteUserData() {
        Task {
            await SwiftAnalytics.shared.deleteUser("test-user")
            logEvent("User Data Deletion Requested")
        }
    }
    
    func flushEvents() {
        Task {
            await SwiftAnalytics.shared.flush()
            logEvent("Events Flushed")
            updateQueueSize()
        }
    }
}

struct LoggedEvent: Identifiable {
    let id: String
    let name: String
    let properties: String
    let timestamp: String
}

