//
//  Transport.swift
//  Axyle
//
//  Transport layer for sending events to the analytics API
//

import Foundation

struct TransportConfig {
    let apiKey: String
    let baseUrl: String
    let debug: Bool
}

class Transport {
    private var config: TransportConfig
    private let logger: Logger
    private let session: URLSession
    
    init(config: TransportConfig, logger: Logger) {
        self.config = config
        self.logger = logger
        
        // Create custom URLSession with proper configuration for production
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30.0
        configuration.timeoutIntervalForResource = 60.0
        configuration.httpMaximumConnectionsPerHost = 5
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        self.session = URLSession(configuration: configuration)
    }
    
    /// Send a batch of events to the API
    func sendBatch(events: [AnalyticsEvent]) async -> [String] {
        if events.isEmpty {
            return []
        }
        
        // Split into smaller batches if needed
        let batches = createBatches(events)
        var sentEventIds: [String] = []
        
        for batch in batches {
            let success = await sendBatchWithRetry(batch)
            if success {
                sentEventIds.append(contentsOf: batch.map { $0.id })
            }
        }
        
        return sentEventIds
    }
    
    /// Send a single batch with retry logic
    private func sendBatchWithRetry(_ events: [AnalyticsEvent]) async -> Bool {
        var attempt = 0
        
        while attempt < RetryConfig.maxRetries {
            do {
                let success = try await makeRequest(events)
                if success {
                    logger.log("Successfully sent \(events.count) events")
                    return true
                }
            } catch let error as AnalyticsError {
                logger.warn("Analytics error on attempt \(attempt + 1): \(error.localizedDescription)")
                // Don't retry authentication errors
                if case .authenticationFailed = error {
                    return false
                }
            } catch {
                logger.warn("Network error on attempt \(attempt + 1): \(error.localizedDescription)")
            }
            
            // Calculate backoff delay
            if attempt < RetryConfig.maxRetries - 1 {
                let delay = calculateBackoff(
                    attempt: attempt,
                    initialDelay: RetryConfig.initialDelay,
                    maxDelay: RetryConfig.maxDelay,
                    multiplier: RetryConfig.backoffMultiplier
                )
                logger.log("Waiting \(delay)s before retry...")
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
            
            attempt += 1
        }
        
        return false
    }
    
    /// Make HTTP request to the API
    private func makeRequest(_ events: [AnalyticsEvent]) async throws -> Bool {
        // Validate and construct URL safely
        guard let baseURL = URL(string: config.baseUrl),
              let url = URL(string: "/api/events", relativeTo: baseURL) else {
            throw AnalyticsError.invalidURL("Invalid base URL: \(config.baseUrl)")
        }
        
        // Enforce HTTPS in production (allow HTTP only for localhost in debug)
        let isLocalhost = url.host == "localhost" || url.host == "127.0.0.1"
        let isHTTPS = url.scheme?.lowercased() == "https"
        if !isHTTPS && !(isLocalhost && config.debug) {
            throw AnalyticsError.insecureConnection("HTTPS required for production. URL: \(url.absoluteString)")
        }
        
        // Validate API key
        guard !config.apiKey.isEmpty else {
            throw AnalyticsError.invalidAPIKey("API key cannot be empty")
        }
        
        logger.log("Sending \(events.count) events to \(url.absoluteString)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // Use X-API-Key header for API authentication
        request.setValue(config.apiKey, forHTTPHeaderField: "X-API-Key")
        // Set timeout to prevent hanging requests
        request.timeoutInterval = 30.0
        
        // Encode events to JSON
        let encoder = JSONEncoder()
        let eventsData = try encoder.encode(events)
        let eventsJson = try JSONSerialization.jsonObject(with: eventsData) as? [[String: Any]] ?? []
        
        let requestBody: [String: Any] = [
            "events": eventsJson,
            "sentAt": ISO8601DateFormatter().string(from: Date())
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalyticsError.invalidResponse("Invalid HTTP response")
        }
        
        if httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 {
            logger.log("API request successful: \(httpResponse.statusCode)")
            return true
        } else if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
            // Authentication/authorization error - don't retry
            logger.error("Authentication error \(httpResponse.statusCode), not retrying")
            throw AnalyticsError.authenticationFailed("API key authentication failed")
        } else if httpResponse.statusCode >= 400 && httpResponse.statusCode < 500 {
            // Client error - don't retry
            logger.error("Client error \(httpResponse.statusCode), not retrying")
            return false
        } else {
            // Server error - will retry
            logger.warn("Server error \(httpResponse.statusCode), will retry")
            throw AnalyticsError.serverError(httpResponse.statusCode)
        }
    }
    
    /// Split events into batches based on size and count limits
    private func createBatches(_ events: [AnalyticsEvent]) -> [[AnalyticsEvent]] {
        var batches: [[AnalyticsEvent]] = []
        var currentBatch: [AnalyticsEvent] = []
        var currentBatchSize = 0
        
        for event in events {
            // Estimate event size
            let eventSize = estimateObjectSize(event)
            
            // Check if adding this event would exceed limits
            if currentBatch.count >= Limits.maxEventsPerBatch ||
               currentBatchSize + eventSize > Limits.maxBatchSize {
                // Start new batch
                if !currentBatch.isEmpty {
                    batches.append(currentBatch)
                }
                currentBatch = [event]
                currentBatchSize = eventSize
            } else {
                // Add to current batch
                currentBatch.append(event)
                currentBatchSize += eventSize
            }
        }
        
        // Add final batch
        if !currentBatch.isEmpty {
            batches.append(currentBatch)
        }
        
        return batches
    }
    
    /// Update API key
    func updateApiKey(_ apiKey: String) {
        config = TransportConfig(apiKey: apiKey, baseUrl: config.baseUrl, debug: config.debug)
    }
    
    /// Update base URL
    func updateBaseUrl(_ baseUrl: String) {
        config = TransportConfig(apiKey: config.apiKey, baseUrl: baseUrl, debug: config.debug)
    }
}

