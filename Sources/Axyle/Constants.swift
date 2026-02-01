//
//  Constants.swift
//  Axyle
//
//  Analytics SDK constants
//

import Foundation

struct StorageKeys {
    static let eventsQueue = "axyle_events_queue"
    static let anonymousId = "axyle_anonymous_id"
    static let userId = "axyle_user_id"
    static let sessionData = "axyle_session_data"
    static let optOut = "axyle_opt_out"
}

public struct DefaultConfig {
    public static let baseUrl = "https://axyle-server-production.up.railway.app"
    public static let debug = false
    public static let maxQueueSize = 100
    public static let flushInterval: TimeInterval = 10.0 // 10 seconds
    public static let sessionTimeout: TimeInterval = 30 * 60 // 30 minutes
    public static let environment = "prod"
}

struct SchemaVersion {
    static let version = "1.0.0"
}

struct Limits {
    static let maxEventSize = 32 * 1024 // 32KB per event
    static let maxBatchSize = 500 * 1024 // 500KB per batch
    static let maxEventsPerBatch = 100
}

struct RetryConfig {
    static let maxRetries = 3
    static let initialDelay: TimeInterval = 1.0 // 1 second
    static let maxDelay: TimeInterval = 32.0 // 32 seconds
    static let backoffMultiplier: Double = 2.0
}

struct AutoTrackedEvents {
    static let appOpened = "App Opened"
    static let appBackgrounded = "App Backgrounded"
    static let appForegrounded = "App Foregrounded"
    static let sessionStarted = "Session Started"
    static let sessionEnded = "Session Ended"
    static let screenViewed = "Screen Viewed"
}

