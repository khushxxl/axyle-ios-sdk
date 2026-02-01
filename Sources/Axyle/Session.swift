//
//  Session.swift
//  Axyle
//
//  Session management with timeout
//

import Foundation

class SessionManager {
    private let sessionTimeout: TimeInterval
    private var currentSession: SessionData?
    private let logger: Logger
    private var onSessionStart: ((String) -> Void)?
    private var onSessionEnd: ((String, TimeInterval) -> Void)?
    
    init(
        sessionTimeout: TimeInterval,
        logger: Logger,
        callbacks: (
            onSessionStart: ((String) -> Void)?,
            onSessionEnd: ((String, TimeInterval) -> Void)?
        )? = nil
    ) {
        self.sessionTimeout = sessionTimeout
        self.logger = logger
        self.onSessionStart = callbacks?.onSessionStart
        self.onSessionEnd = callbacks?.onSessionEnd
    }
    
    /// Initialize session manager
    func initialize() {
        let savedSession = Storage.getSessionData()
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        
        if let session = savedSession {
            let timeSinceLastActivity = TimeInterval(now - session.lastActivityTime) / 1000.0
            
            if timeSinceLastActivity < sessionTimeout {
                // Resume existing session
                currentSession = session
                logger.log("Resumed existing session: \(session.sessionId)")
                updateActivity()
            } else {
                // Session expired, end it and start new one
                logger.log("Session expired, starting new session")
                endSession(session)
                startNewSession()
            }
        } else {
            // No existing session, start new one
            startNewSession()
        }
    }
    
    /// Get current session ID
    func getSessionId() -> String? {
        return currentSession?.sessionId
    }
    
    /// Update last activity time
    func updateActivity() {
        guard var session = currentSession else { return }
        
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let timeSinceLastActivity = TimeInterval(now - session.lastActivityTime) / 1000.0
        
        // If session expired, end it and start new one
        if timeSinceLastActivity >= sessionTimeout {
            logger.log("Session timeout detected, starting new session")
            endSession(session)
            startNewSession()
        } else {
            // Update activity time
            session = SessionData(
                sessionId: session.sessionId,
                startTime: session.startTime,
                lastActivityTime: now
            )
            currentSession = session
            Storage.saveSessionData(session)
        }
    }
    
    /// Start a new session
    private func startNewSession() {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let sessionId = "session_\(now)_\(UUID().uuidString.prefix(8))"
        
        let session = SessionData(
            sessionId: sessionId,
            startTime: now,
            lastActivityTime: now
        )
        
        currentSession = session
        Storage.saveSessionData(session)
        logger.log("Started new session: \(sessionId)")
        
        // Trigger callback
        onSessionStart?(sessionId)
    }
    
    /// End a session
    private func endSession(_ session: SessionData) {
        let duration = TimeInterval(session.lastActivityTime - session.startTime) / 1000.0
        logger.log("Ended session \(session.sessionId), duration: \(duration)s")
        
        // Trigger callback
        onSessionEnd?(session.sessionId, duration)
    }
    
    /// Force end current session
    func forceEndSession() {
        if let session = currentSession {
            endSession(session)
            Storage.clearSessionData()
            currentSession = nil
        }
    }
    
    /// Reset session (start fresh)
    func reset() {
        forceEndSession()
        startNewSession()
    }
}

