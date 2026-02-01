//
//  Types.swift
//  Axyle
//
//  Core type definitions
//

import Foundation

/// Configuration for Axyle SDK
public struct AxyleConfig {
    /// API key for authenticating with the analytics platform
    public let apiKey: String
    /// Optional user ID to associate events with
    public var userId: String?
    /// Environment: dev or prod
    public var environment: String
    /// Enable debug logging
    public var debug: Bool
    /// Maximum number of events to queue before forcing a flush
    public var maxQueueSize: Int
    /// Maximum time (seconds) to wait before flushing events
    public var flushInterval: TimeInterval
    /// Session timeout in seconds (default: 30 minutes)
    public var sessionTimeout: TimeInterval
    /// Base URL for API
    public var baseUrl: String
    
    public init(
        apiKey: String,
        userId: String? = nil,
        environment: String = DefaultConfig.environment,
        debug: Bool = DefaultConfig.debug,
        maxQueueSize: Int = DefaultConfig.maxQueueSize,
        flushInterval: TimeInterval = DefaultConfig.flushInterval,
        sessionTimeout: TimeInterval = DefaultConfig.sessionTimeout,
        baseUrl: String = DefaultConfig.baseUrl
    ) {
        // Trim and sanitize inputs
        self.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        self.userId = userId?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.environment = environment.lowercased()
        self.debug = debug
        // Clamp values to valid ranges
        self.maxQueueSize = max(1, min(maxQueueSize, 10000))
        self.flushInterval = max(0.1, min(flushInterval, 3600))
        self.sessionTimeout = max(1, min(sessionTimeout, 86400))
        self.baseUrl = baseUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Validate configuration and throw error if invalid
    public func validate() throws {
        // Validate API key
        guard !apiKey.isEmpty else {
            throw AnalyticsError.invalidAPIKey("API key cannot be empty")
        }
        
        // Validate environment
        let validEnvironments = ["dev", "prod", "staging"]
        guard validEnvironments.contains(environment) else {
            throw AnalyticsError.invalidURL("Invalid environment: \(environment). Must be one of: \(validEnvironments.joined(separator: ", "))")
        }
        
        // Validate base URL
        guard let url = URL(string: baseUrl), url.scheme != nil else {
            throw AnalyticsError.invalidURL("Invalid base URL: \(baseUrl)")
        }
    }
}

/// Event properties dictionary
public typealias EventProperties = [String: Any]

/// User traits dictionary
public typealias UserTraits = [String: Any]

/// Analytics event model
public struct AnalyticsEvent: Codable {
    /// Unique event ID
    public let id: String
    /// Event name
    public let name: String
    /// Event properties
    public let properties: [String: AnyCodable]
    /// Timestamp when event occurred
    public let timestamp: Int64
    /// User ID (anonymous or identified)
    public let userId: String
    /// Anonymous user ID (persists across sessions)
    public let anonymousId: String
    /// Session ID
    public let sessionId: String
    /// Device metadata
    public let context: EventContext
    /// Schema version
    public let schemaVersion: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, properties, timestamp, userId, anonymousId, sessionId, context, schemaVersion
    }
}

/// Event context with device and app information
public struct EventContext: Codable {
    /// App information
    public let app: AppInfo
    /// Device information
    public let device: DeviceInfo
    /// OS information
    public let os: OSInfo
    /// Screen information
    public let screen: ScreenInfo
    /// Locale
    public let locale: String
    /// Timezone
    public let timezone: String
    /// Environment
    public let environment: String
}

/// App information
public struct AppInfo: Codable {
    public let name: String
    public let version: String
    public let build: String
    public let namespace: String
}

/// Device information
public struct DeviceInfo: Codable {
    public let id: String?
    public let manufacturer: String?
    public let model: String?
    public let name: String?
    public let type: String
    public let brand: String?
}

/// OS information
public struct OSInfo: Codable {
    public let name: String
    public let version: String
}

/// Screen information
public struct ScreenInfo: Codable {
    public let width: Int
    public let height: Int
    public let density: Double
}

/// Session data
public struct SessionData: Codable {
    public let sessionId: String
    public let startTime: Int64
    public let lastActivityTime: Int64
}

/// Analytics SDK errors
public enum AnalyticsError: LocalizedError {
    case invalidURL(String)
    case insecureConnection(String)
    case invalidAPIKey(String)
    case invalidResponse(String)
    case authenticationFailed(String)
    case serverError(Int)
    case networkError(Error)
    case encodingError(String)
    case queueFull
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL(let message):
            return "Invalid URL: \(message)"
        case .insecureConnection(let message):
            return "Insecure connection: \(message)"
        case .invalidAPIKey(let message):
            return "Invalid API key: \(message)"
        case .invalidResponse(let message):
            return "Invalid response: \(message)"
        case .authenticationFailed(let message):
            return "Authentication failed: \(message)"
        case .serverError(let code):
            return "Server error: HTTP \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .encodingError(let message):
            return "Encoding error: \(message)"
        case .queueFull:
            return "Event queue is full"
        }
    }
}

/// Helper type for encoding/decoding Any values
public struct AnyCodable: Codable {
    public let value: Any
    
    public init(_ value: Any) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if container.decodeNil() {
            value = NSNull()
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable value cannot be decoded")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case is NSNull:
            try container.encodeNil()
        default:
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: container.codingPath, debugDescription: "AnyCodable value cannot be encoded"))
        }
    }
}

