//
//  SessionAnalytics.swift
//  Axyle
//
//  Local session analytics for real-time event tracking and debugging
//

import Foundation

/// Statistics for the current session
public struct SessionAnalyticsStats {
    /// Total number of events tracked in current session
    public let totalEvents: Int

    /// Events grouped by event type/name
    public let eventsByType: [String: Int]

    /// Events grouped by screen
    public let eventsByScreen: [String: Int]

    /// Session start time (Unix milliseconds)
    public let sessionStartTime: Int64

    /// Current session duration (milliseconds)
    public let sessionDuration: Int64

    /// Last event time (Unix milliseconds)
    public let lastEventTime: Int64?
}

/// Local session analytics tracker
/// Tracks events in memory for the current session to provide real-time statistics
/// Useful for debugging and showing analytics dashboards to users
public class SessionAnalytics {
    private var events: [AnalyticsEvent] = []
    private var sessionStartTime: Int64
    private var lastEventTime: Int64?

    /// Initialize with session start time
    public init(sessionStartTime: Int64) {
        self.sessionStartTime = sessionStartTime
    }

    /// Add event to session analytics
    public func addEvent(_ event: AnalyticsEvent) {
        events.append(event)
        lastEventTime = Int64(Date().timeIntervalSince1970 * 1000)
    }

    /// Get session statistics
    public func getStats() -> SessionAnalyticsStats {
        // Count events by type
        var eventsByType: [String: Int] = [:]
        var eventsByScreen: [String: Int] = [:]

        for event in events {
            // Count by event type
            eventsByType[event.name, default: 0] += 1

            // Count by screen (if screen property exists)
            if let screenValue = event.properties["screen"],
               let screen = screenValue.value as? String {
                eventsByScreen[screen, default: 0] += 1
            }
        }

        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return SessionAnalyticsStats(
            totalEvents: events.count,
            eventsByType: eventsByType,
            eventsByScreen: eventsByScreen,
            sessionStartTime: sessionStartTime,
            sessionDuration: now - sessionStartTime,
            lastEventTime: lastEventTime
        )
    }

    /// Get all events for current session
    public func getEvents() -> [AnalyticsEvent] {
        return events
    }

    /// Get events filtered by type/name
    public func getEventsByType(_ eventName: String) -> [AnalyticsEvent] {
        return events.filter { $0.name == eventName }
    }

    /// Clear all tracked events
    public func clear() {
        events.removeAll()
        lastEventTime = nil
    }

    /// Reset session analytics with new start time
    /// Called when a new session begins
    public func resetSession(_ sessionStartTime: Int64) {
        self.sessionStartTime = sessionStartTime
        clear()
    }
}
