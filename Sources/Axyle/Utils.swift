//
//  Utils.swift
//  Axyle
//
//  Utility functions
//

import Foundation

/// Generate a UUID string
func generateUUID() -> String {
    return UUID().uuidString
}

/// Validate event name
func isValidEventName(_ name: String) -> Bool {
    // Event names must be non-empty, reasonable length, and alphanumeric with spaces/underscores/dashes
    guard !name.isEmpty && name.count <= 100 else {
        return false
    }
    
    // Allow alphanumeric, spaces, underscores, dashes, and dots
    let allowedCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: " _-."))
    return name.unicodeScalars.allSatisfy { allowedCharacters.contains($0) }
}

/// Sanitize event properties (remove invalid types and limit size)
func sanitizeProperties(_ properties: EventProperties) -> [String: AnyCodable] {
    var sanitized: [String: AnyCodable] = [:]
    
    // Limit number of properties to prevent abuse
    let maxProperties = 100
    let limitedProperties = Array(properties.prefix(maxProperties))
    
    for (key, value) in limitedProperties {
        // Validate key
        guard key.count <= 100, key.count > 0 else {
            continue
        }
        
        // Only allow primitive types and arrays/dictionaries of primitives
        if let sanitizedValue = sanitizeValue(value) {
            sanitized[key] = AnyCodable(sanitizedValue)
        }
    }
    
    return sanitized
}

/// Sanitize a single value
private func sanitizeValue(_ value: Any) -> Any? {
    switch value {
    case is String, is Int, is Double, is Bool:
        return value
    case let array as [Any]:
        // Limit array size and sanitize elements
        let limited = Array(array.prefix(50))
        return limited.compactMap { sanitizeValue($0) }
    case let dict as [String: Any]:
        // Limit dictionary size and sanitize values
        let limited = Dictionary(uniqueKeysWithValues: Array(dict.prefix(50)))
        var sanitized: [String: Any] = [:]
        for (k, v) in limited {
            if let sv = sanitizeValue(v) {
                sanitized[k] = sv
            }
        }
        return sanitized.isEmpty ? nil : sanitized
    case is NSNull:
        return NSNull()
    default:
        // For complex objects, convert to string representation
        // Arrays and dictionaries are already handled above
        return String(describing: value)
    }
}

/// Calculate exponential backoff delay
func calculateBackoff(attempt: Int, initialDelay: TimeInterval, maxDelay: TimeInterval, multiplier: Double) -> TimeInterval {
    let delay = initialDelay * pow(multiplier, Double(attempt))
    return min(delay, maxDelay)
}

/// Estimate object size in bytes (rough approximation)
func estimateObjectSize(_ object: Any) -> Int {
    // Try to encode as JSON to get size
    if let event = object as? AnalyticsEvent,
       let data = try? JSONEncoder().encode(event) {
        return data.count
    }
    // Fallback: try JSONSerialization for dictionaries
    if let dict = object as? [String: Any],
       let data = try? JSONSerialization.data(withJSONObject: dict) {
        return data.count
    }
    return 1024 // Default estimate
}

/// Create a logger based on debug flag
func createLogger(debug: Bool) -> Logger {
    return Logger(debug: debug)
}

/// Simple logger
public struct Logger {
    public let debug: Bool
    
    public init(debug: Bool) {
        self.debug = debug
    }
    
    public func log(_ message: String) {
        if debug {
            print("[Axyle] \(message)")
        }
    }
    
    public func error(_ message: String, error: Error? = nil) {
        if debug {
            print("[Axyle] ERROR: \(message)")
            if let error = error {
                print("[Axyle] Error details: \(error.localizedDescription)")
            }
        }
    }
    
    public func warn(_ message: String) {
        if debug {
            print("[Axyle] WARN: \(message)")
        }
    }
}

