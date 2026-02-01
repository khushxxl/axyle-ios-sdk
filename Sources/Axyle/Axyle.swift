//
//  Axyle.swift
//  Axyle
//
//  Main SDK client
//

import Foundation
#if os(iOS) || os(tvOS)
import UIKit
#endif

/// Alias for Xcode projects that add the package as "SwiftAnalytics"
public typealias SwiftAnalytics = Axyle

/// Main Axyle SDK class
public class Axyle {
    private var config: AxyleConfig
    private var logger: Logger
    private var sessionManager: SessionManager?
    private var transport: Transport?
    private var queue: EventQueue?
    private var sessionAnalytics: SessionAnalytics?
    private var anonymousId: String = ""
    private var userId: String?
    private var isInitialized = false
    private var isOptedOut = false
    
    #if os(iOS) || os(tvOS)
    private var appStateObserver: NSObjectProtocol?
    #endif
    
    /// Shared singleton instance
    public static let shared = Axyle()
    
    private init() {
        // Initialize with defaults (will be replaced by initialize call)
        self.config = AxyleConfig(apiKey: "")
        self.logger = createLogger(debug: config.debug)
    }
    
    /// Initialize the SDK with just an API key
    public func initialize(apiKey: String) async throws {
        // Prevent re-initialization if already initialized (unless explicitly reset)
        if isInitialized {
            logger.warn("SDK already initialized. Call shutdown() before re-initializing if needed.")
            return
        }
        
        // Create config with defaults
        let config = AxyleConfig(apiKey: apiKey)
        
        // Validate configuration
        try config.validate()
        
        self.config = config
        self.logger = createLogger(debug: config.debug)
        
        // Check opt-out status
        isOptedOut = Storage.isOptedOut()
        if isOptedOut {
            logger.log("User has opted out, analytics disabled")
            isInitialized = true
            return
        }
        
        // Load anonymous ID
        anonymousId = Storage.getAnonymousId()
        
        // Load user ID if provided or from storage
        if let configUserId = config.userId {
            userId = configUserId
            Storage.setUserId(configUserId)
        } else {
            userId = Storage.getUserId()
        }
        
        // Initialize session manager
        sessionManager = SessionManager(
            sessionTimeout: config.sessionTimeout,
            logger: logger,
            callbacks: (
                onSessionStart: { [weak self] sessionId in
                    let startTime = Int64(Date().timeIntervalSince1970 * 1000)

                    // Initialize or reset session analytics
                    if let analytics = self?.sessionAnalytics {
                        analytics.resetSession(startTime)
                    } else {
                        self?.sessionAnalytics = SessionAnalytics(sessionStartTime: startTime)
                    }

                    Task { [weak self] in
                        await self?.trackAutoEvent(AutoTrackedEvents.sessionStarted, properties: ["sessionId": sessionId])
                    }
                },
                onSessionEnd: { [weak self] sessionId, duration in
                    Task { [weak self] in
                        await self?.trackAutoEvent(AutoTrackedEvents.sessionEnded, properties: [
                            "sessionId": sessionId,
                            "duration": duration
                        ])
                    }
                }
            )
        )
        sessionManager?.initialize()

        // Initialize session analytics
        let sessionStartTime = Int64(Date().timeIntervalSince1970 * 1000)
        sessionAnalytics = SessionAnalytics(sessionStartTime: sessionStartTime)

        // Initialize transport and queue if API key is provided
        if !config.apiKey.isEmpty {
            transport = Transport(
                config: TransportConfig(
                    apiKey: config.apiKey,
                    baseUrl: config.baseUrl,
                    debug: config.debug
                ),
                logger: logger
            )
            
            queue = EventQueue(
                config: QueueConfig(
                    maxQueueSize: config.maxQueueSize,
                    flushInterval: config.flushInterval
                ),
                transport: transport!,
                logger: logger
            )
            
            queue?.initialize()
            logger.log("Event queue initialized")
        } else {
            logger.log("No API key provided, events will only be tracked locally")
        }
        
        // Set initialized BEFORE tracking auto events
        isInitialized = true
        logger.log("Axyle initialized successfully")
        
        // Track app opened
        await trackAutoEvent(AutoTrackedEvents.appOpened)
        
        // Set up app state listener
        setupAppStateListener()
    }
    
    /// Track a custom event
    public func track(_ eventName: String, properties: EventProperties = [:]) async {
        // Check if initialized and not opted out
        guard isInitialized else {
            logger.warn("SDK not initialized, call initialize() first")
            return
        }
        
        guard !isOptedOut else {
            return
        }
        
        // Validate event name
        guard isValidEventName(eventName) else {
            logger.error("Invalid event name: \(eventName)")
            return
        }
        
        // Update session activity
        sessionManager?.updateActivity()
        
        // Create event
        guard let event = await createEvent(name: eventName, properties: properties) else {
            return
        }

        // Add event to session analytics for local tracking
        sessionAnalytics?.addEvent(event)

        // Queue event for sending to API (if queue is initialized)
        // Events are batched and sent via periodic timer for better performance
        if let queue = queue {
            queue.enqueue(event)
        }
    }
    
    /// Identify a user
    public func identify(_ userId: String, traits: UserTraits = [:]) async {
        guard isInitialized, !isOptedOut else {
            return
        }
        
        // Validate user ID
        let trimmedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUserId.isEmpty, trimmedUserId.count <= 255 else {
            logger.error("Invalid user ID: must be non-empty and <= 255 characters")
            return
        }
        
        // Store previous user ID before updating
        let previousUserId = self.userId
        
        // Store new user ID
        self.userId = trimmedUserId
        Storage.setUserId(trimmedUserId)
        
        // Track identify event with traits
        var properties: EventProperties = traits
        if let previousUserId = previousUserId {
            properties["previousUserId"] = previousUserId
        }
        await track("User Identified", properties: properties)
        
        logger.log("User identified: \(trimmedUserId)")
    }
    
    /// Reset user data (logout)
    public func reset() async {
        guard isInitialized else {
            return
        }
        
        // Clear user ID
        userId = nil
        Storage.clearUserId()
        
        // Reset session
        sessionManager?.reset()
        
        logger.log("User data reset")
    }
    
    /// Opt out of tracking
    public func optOut() async {
        isOptedOut = true
        Storage.setOptOut(true)
        logger.log("User opted out")
    }
    
    /// Opt back in to tracking
    public func optIn() async {
        isOptedOut = false
        Storage.setOptOut(false)
        
        // Reinitialize session if needed
        if sessionManager?.getSessionId() == nil {
            sessionManager = SessionManager(
                sessionTimeout: config.sessionTimeout,
                logger: logger
            )
            sessionManager?.initialize()
        }
        
        logger.log("User opted in")
    }
    
    /// Delete user data
    public func deleteUser(_ userId: String) async {
        guard isInitialized else {
            return
        }
        
        // Validate user ID
        let trimmedUserId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedUserId.isEmpty else {
            logger.error("Invalid user ID for deletion")
            return
        }
        
        // Track deletion request
        await track("User Deletion Requested", properties: ["userId": trimmedUserId])
        
        // Clear local data
        Storage.clearAll()
        
        // Reset internal state
        self.userId = nil
        self.anonymousId = Storage.getAnonymousId() // Generate new anonymous ID
        
        logger.log("User deletion requested: \(trimmedUserId)")
    }
    
    /// Flush events immediately
    public func flush() async {
        await queue?.flush()
    }
    
    /// Clear all queued events (for testing/debugging)
    public func clearQueue() {
        queue?.clear()
    }

    // MARK: - Session Analytics

    /// Get current session statistics
    /// Returns real-time analytics for the current session including event counts and duration
    public func getSessionStats() -> SessionAnalyticsStats? {
        return sessionAnalytics?.getStats()
    }

    /// Get all events tracked in the current session
    /// Useful for debugging and showing analytics dashboards
    public func getSessionEvents() -> [AnalyticsEvent] {
        return sessionAnalytics?.getEvents() ?? []
    }

    /// Get events filtered by event type/name
    /// - Parameter eventName: The event name to filter by (e.g., "Button Clicked")
    /// - Returns: Array of events matching the specified name
    public func getEventsByType(_ eventName: String) -> [AnalyticsEvent] {
        return sessionAnalytics?.getEventsByType(eventName) ?? []
    }

    // MARK: - Private Methods
    
    /// Create an event object
    private func createEvent(name: String, properties: EventProperties) async -> AnalyticsEvent? {
        let context = ContextCollector.getContext(environment: config.environment)
        
        // Get session ID, fallback to generating a temporary one if not available
        var sessionId = sessionManager?.getSessionId()
        if sessionId == nil {
            sessionId = "temp_session_\(Int64(Date().timeIntervalSince1970 * 1000))"
            logger.warn("Session not initialized, using temporary session ID")
        }
        
        return AnalyticsEvent(
            id: generateUUID(),
            name: name,
            properties: sanitizeProperties(properties),
            timestamp: Int64(Date().timeIntervalSince1970 * 1000),
            userId: userId ?? anonymousId,
            anonymousId: anonymousId,
            sessionId: sessionId!,
            context: context,
            schemaVersion: SchemaVersion.version
        )
    }
    
    /// Track an auto event
    private func trackAutoEvent(_ eventName: String, properties: EventProperties = [:]) async {
        await track(eventName, properties: properties)
    }
    
    /// Set up app state listener for background/foreground tracking
    private func setupAppStateListener() {
        #if os(iOS) || os(tvOS)
        let center = NotificationCenter.default
        appStateObserver = center.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { [weak self] in
                await self?.trackAutoEvent(AutoTrackedEvents.appBackgrounded)
                // Flush events when app goes to background
                await self?.flush()
            }
        }
        
        center.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { [weak self] in
                await self?.trackAutoEvent(AutoTrackedEvents.appForegrounded)
                self?.sessionManager?.updateActivity()
            }
        }
        
        // Handle app termination
        center.addObserver(
            forName: UIApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { [weak self] in
                await self?.shutdown()
            }
        }
        #endif
    }
    
    /// Cleanup resources
    public func shutdown() async {
        guard isInitialized else {
            return
        }
        
        #if os(iOS) || os(tvOS)
        if let observer = appStateObserver {
            NotificationCenter.default.removeObserver(observer)
            appStateObserver = nil
        }
        #endif
        
        // Shutdown queue (flushes remaining events)
        await queue?.shutdown()
        
        // Clear references
        queue = nil
        transport = nil
        sessionManager = nil
        sessionAnalytics = nil

        // Clear storage (important for testing)
        Storage.clearAll()

        isInitialized = false
        logger.log("Axyle shut down")
    }
}

// MARK: - Convenience Functions

/// Track a screen view
public func trackScreen(_ screenName: String, properties: EventProperties = [:]) {
    Task {
        var props = properties
        props["screen"] = screenName
        await Axyle.shared.track(AutoTrackedEvents.screenViewed, properties: props)
    }
}

