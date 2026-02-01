//
//  Storage.swift
//  Axyle
//
//  Storage layer using UserDefaults for persistence
//

import Foundation

class Storage {
    private static let userDefaults = UserDefaults.standard
    // Serial queue for thread-safe operations
    private static let accessQueue = DispatchQueue(label: "com.axyle.analytics.storage", qos: .utility)
    
    /// Get all queued events (thread-safe)
    static func getQueuedEvents() -> [AnalyticsEvent] {
        return accessQueue.sync {
        guard let data = userDefaults.data(forKey: StorageKeys.eventsQueue),
              let events = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) else {
            return []
        }
            // Enforce maximum queue size to prevent memory issues
            let maxEvents = Limits.maxEventsPerBatch * 10 // Allow 10x batch size in queue
            if events.count > maxEvents {
                // Keep only the most recent events
                return Array(events.suffix(maxEvents))
            }
        return events
        }
    }
    
    /// Save events to queue (thread-safe)
    static func saveQueuedEvents(_ events: [AnalyticsEvent]) {
        accessQueue.async {
        guard let data = try? JSONEncoder().encode(events) else {
            return
        }
        userDefaults.set(data, forKey: StorageKeys.eventsQueue)
        }
    }
    
    /// Add event to queue (thread-safe)
    static func addEventToQueue(_ event: AnalyticsEvent) {
        accessQueue.async {
            // Get events directly to avoid deadlock
            var events: [AnalyticsEvent]
            if let data = userDefaults.data(forKey: StorageKeys.eventsQueue),
               let decodedEvents = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) {
                events = decodedEvents
            } else {
                // No existing events, create new array
                events = []
            }
            
            // Prevent queue from growing unbounded
            let maxEvents = Limits.maxEventsPerBatch * 10
            if events.count >= maxEvents {
                // Remove oldest events to make room
                events.removeFirst(events.count - maxEvents + 1)
            }
            events.append(event)
            
            // Save directly
            if let data = try? JSONEncoder().encode(events) {
                userDefaults.set(data, forKey: StorageKeys.eventsQueue)
            }
        }
    }
    
    /// Remove events from queue (thread-safe)
    static func removeEventsFromQueue(_ eventIds: [String]) {
        accessQueue.async {
            // Get events directly to avoid deadlock
            guard let data = userDefaults.data(forKey: StorageKeys.eventsQueue),
                  let events = try? JSONDecoder().decode([AnalyticsEvent].self, from: data) else {
                return
            }
            
        let filtered = events.filter { !eventIds.contains($0.id) }
            
            // Save directly
            if let data = try? JSONEncoder().encode(filtered) {
                userDefaults.set(data, forKey: StorageKeys.eventsQueue)
            }
        }
    }
    
    /// Clear all queued events (thread-safe)
    static func clearQueue() {
        accessQueue.async {
        userDefaults.removeObject(forKey: StorageKeys.eventsQueue)
        }
    }
    
    /// Get anonymous ID (create if doesn't exist) (thread-safe)
    static func getAnonymousId() -> String {
        return accessQueue.sync {
        if let id = userDefaults.string(forKey: StorageKeys.anonymousId) {
            return id
        }
        
        let id = "anon_\(Int64(Date().timeIntervalSince1970 * 1000))_\(UUID().uuidString.prefix(8))"
        userDefaults.set(id, forKey: StorageKeys.anonymousId)
        return id
        }
    }
    
    /// Get user ID (thread-safe)
    static func getUserId() -> String? {
        return accessQueue.sync {
        return userDefaults.string(forKey: StorageKeys.userId)
        }
    }
    
    /// Set user ID (thread-safe)
    static func setUserId(_ userId: String) {
        accessQueue.async {
        userDefaults.set(userId, forKey: StorageKeys.userId)
        }
    }
    
    /// Clear user ID (thread-safe)
    static func clearUserId() {
        accessQueue.async {
        userDefaults.removeObject(forKey: StorageKeys.userId)
        }
    }
    
    /// Get session data (thread-safe)
    static func getSessionData() -> SessionData? {
        return accessQueue.sync {
        guard let data = userDefaults.data(forKey: StorageKeys.sessionData),
              let session = try? JSONDecoder().decode(SessionData.self, from: data) else {
            return nil
        }
        return session
        }
    }
    
    /// Save session data (thread-safe)
    static func saveSessionData(_ session: SessionData) {
        accessQueue.async {
        guard let data = try? JSONEncoder().encode(session) else {
            return
        }
        userDefaults.set(data, forKey: StorageKeys.sessionData)
        }
    }
    
    /// Clear session data (thread-safe)
    static func clearSessionData() {
        accessQueue.async {
        userDefaults.removeObject(forKey: StorageKeys.sessionData)
        }
    }
    
    /// Check if user has opted out (thread-safe)
    static func isOptedOut() -> Bool {
        return accessQueue.sync {
        return userDefaults.bool(forKey: StorageKeys.optOut)
        }
    }
    
    /// Set opt-out status (thread-safe)
    static func setOptOut(_ optOut: Bool) {
        accessQueue.async {
        userDefaults.set(optOut, forKey: StorageKeys.optOut)
        }
    }
    
    /// Clear all analytics data (thread-safe)
    static func clearAll() {
        accessQueue.async {
        userDefaults.removeObject(forKey: StorageKeys.eventsQueue)
        userDefaults.removeObject(forKey: StorageKeys.userId)
        userDefaults.removeObject(forKey: StorageKeys.sessionData)
        userDefaults.removeObject(forKey: StorageKeys.optOut)
        // Keep anonymous ID for continuity
        }
    }
}

