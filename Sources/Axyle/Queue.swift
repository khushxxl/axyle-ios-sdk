//
//  Queue.swift
//  Axyle
//
//  Event queue manager
//

import Foundation

struct QueueConfig {
    let maxQueueSize: Int
    let flushInterval: TimeInterval
}

class EventQueue {
    private let config: QueueConfig
    private let transport: Transport
    private let logger: Logger
    private var flushTimer: DispatchSourceTimer?
    private var debounceTimer: Timer?
    private var isFlushing = false
    private let flushQueue = DispatchQueue(label: "com.axyle.analytics.flush", qos: .utility)
    
    init(config: QueueConfig, transport: Transport, logger: Logger) {
        self.config = config
        self.transport = transport
        self.logger = logger
    }
    
    /// Initialize the queue
    func initialize() {
        startFlushTimer()
        Task {
            await flush()
        }
    }
    
    /// Add event to queue
    func enqueue(_ event: AnalyticsEvent) {
        Storage.addEventToQueue(event)
        logger.log("Event queued: \(event.name)")
        
        // Check if we should flush
        let queuedEvents = Storage.getQueuedEvents()
        logger.log("Current queue size: \(queuedEvents.count)/\(config.maxQueueSize)")
        
        if queuedEvents.count >= config.maxQueueSize {
            logger.log("Queue size limit reached, flushing...")
            Task {
                await flush()
            }
        }
    }
    
    /// Flush all queued events (thread-safe)
    func flush() async {
        // Prevent concurrent flushes using actor-like pattern
        return await withCheckedContinuation { continuation in
            flushQueue.async { [weak self] in
                guard let self = self else {
                    continuation.resume()
                    return
                }
                
                // Prevent concurrent flushes
                if self.isFlushing {
                    self.logger.log("Flush already in progress, skipping")
                    continuation.resume()
                    return
                }
                
                self.isFlushing = true
                
                Task {
                    defer {
                        self.isFlushing = false
                        continuation.resume()
                    }
                    
                    let events = Storage.getQueuedEvents()
                    
                    if events.isEmpty {
                        self.logger.log("No events to flush")
                        return
                    }
                    
                    self.logger.log("Flushing \(events.count) events...")
                    
                    // Send events via transport
                    let sentEventIds = await self.transport.sendBatch(events: events)
                    
                    // Remove successfully sent events from queue
                    if !sentEventIds.isEmpty {
                        Storage.removeEventsFromQueue(sentEventIds)
                        self.logger.log("Successfully flushed \(sentEventIds.count) events")
                    }
                    
                    // Check if there are failed events remaining
                    let remainingEvents = Storage.getQueuedEvents()
                    if !remainingEvents.isEmpty {
                        self.logger.warn("\(remainingEvents.count) events failed to send, will retry later")
                    }
                }
            }
        }
    }
    
    /// Schedule a debounced flush (batches events efficiently)
    func scheduleFlush() {
        // Cancel existing debounce timer
        debounceTimer?.invalidate()
        
        // Use shorter interval for debounced flush (1 second) to balance responsiveness and efficiency
        let debounceInterval: TimeInterval = min(1.0, config.flushInterval / 2)
        
        debounceTimer = Timer.scheduledTimer(withTimeInterval: debounceInterval, repeats: false) { [weak self] _ in
            Task { [weak self] in
                await self?.flush()
            }
        }
    }
    
    /// Start periodic flush timer
    private func startFlushTimer() {
        flushTimer?.cancel()

        // Use DispatchSourceTimer on background queue to avoid UI jank
        let timer = DispatchSource.makeTimerSource(queue: flushQueue)
        timer.schedule(deadline: .now() + config.flushInterval, repeating: config.flushInterval)
        timer.setEventHandler { [weak self] in
            Task { [weak self] in
                await self?.flush()
            }
        }
        timer.resume()
        flushTimer = timer

        logger.log("Started flush timer with interval: \(config.flushInterval)s")
    }
    
    /// Stop periodic flush timer
    private func stopFlushTimer() {
        flushTimer?.cancel()
        flushTimer = nil
        debounceTimer?.invalidate()
        debounceTimer = nil
        logger.log("Stopped flush timer")
    }
    
    /// Get queue size
    func getQueueSize() -> Int {
        return Storage.getQueuedEvents().count
    }
    
    /// Clear all queued events
    func clear() {
        Storage.clearQueue()
        logger.log("Queue cleared")
    }
    
    /// Shutdown the queue
    func shutdown() async {
        logger.log("Shutting down event queue...")
        stopFlushTimer()
        await flush()
    }
}

