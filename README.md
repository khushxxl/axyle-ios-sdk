# Axyle SDK

A powerful, privacy-focused analytics SDK for Swift and iOS applications.

## Features

✅ **Automatic Tracking**

- App open, background, foreground events
- Session management (30-minute timeout)
- Screen views
- Device, OS, and app metadata

✅ **Offline Support**

- Persistent event queue with UserDefaults
- Automatic retry with exponential backoff
- Batched event sending

✅ **Privacy First**

- Anonymous user tracking
- User opt-out support
- Data deletion requests
- No PII collected by default

✅ **Performance**

- Never blocks the main thread
- Configurable batch sizes and flush intervals
- Event size validation
- Fail-silent error handling

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/khushxxl/axyle-ios-sdk", from: "1.0.0")
]
```

Or add it via Xcode:

1. File → Add Packages...
2. Enter the repository URL
3. Select version and add to your target

## Quick Start

### 1. Get Your API Key

Get your API key from your analytics platform dashboard.

### 2. Initialize the SDK

```swift
import Axyle

// In your AppDelegate or SceneDelegate
Task {
    await Axyle.shared.initialize(apiKey: "your-api-key-from-platform")
}
```

### 3. Track Events

```swift
// Track custom events
await Axyle.shared.track("Button Clicked", properties: [
    "button": "Sign Up",
    "screen": "Home"
])

// Track with any properties
await Axyle.shared.track("Purchase Completed", properties: [
    "amount": 29.99,
    "currency": "USD",
    "productId": "premium-plan"
])
```

### 4. Identify Users

```swift
// When user logs in
await Axyle.shared.identify("user-123", traits: [
    "email": "user@example.com",
    "plan": "premium",
    "signupDate": "2024-01-01"
])

// When user logs out
await Axyle.shared.reset()
```

## Screen Tracking

### Manual Screen Tracking

Track screens manually in your view controllers:

```swift
import Axyle

class HomeViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackScreen("Home")
    }
}

// With additional properties
class ProfileViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackScreen("Profile", properties: ["userId": "123"])
    }
}
```

## Configuration

```swift
let config = AxyleConfig(
    apiKey: "your-api-key",
    userId: "user-123", // Optional: Pre-identify user
    environment: "prod", // 'dev' | 'prod'
    debug: false, // Enable debug logs
    maxQueueSize: 100, // Max events before auto-flush
    flushInterval: 10.0, // Auto-flush interval (seconds)
    sessionTimeout: 30 * 60, // Session timeout (seconds)
    baseUrl: "https://api.example.com" // Optional: Custom API endpoint
)

await Axyle.shared.initialize(config: config)
```

## API Reference

### `Axyle.shared.initialize(apiKey:)`

Initialize the SDK. Must be called before any other methods.

### `Axyle.shared.track(_:properties:)`

Track a custom event with optional properties.

```swift
await Axyle.shared.track("Video Watched", properties: [
    "videoId": "abc123",
    "duration": 120,
    "quality": "HD"
])
```

### `Axyle.shared.identify(_:traits:)`

Associate events with a user ID and optional traits.

```swift
await Axyle.shared.identify("user-123", traits: [
    "email": "user@example.com",
    "plan": "premium"
])
```

### `Axyle.shared.reset()`

Clear user data and start a new session. Call this on logout.

```swift
await Axyle.shared.reset()
```

### `Axyle.shared.optOut()`

Opt out of tracking. Clears queue and stops sending events.

```swift
await Axyle.shared.optOut()
```

### `Axyle.shared.optIn()`

Opt back in to tracking.

```swift
await Axyle.shared.optIn()
```

### `Axyle.shared.deleteUser(_:)`

Request deletion of user data. Sends deletion request and clears local data.

```swift
await Axyle.shared.deleteUser("user-123")
```

### `Axyle.shared.flush()`

Manually flush queued events to the API.

```swift
await Axyle.shared.flush()
```

## Automatically Tracked Events

The SDK automatically tracks these events:

- **App Opened** - When app launches
- **App Backgrounded** - When app goes to background
- **App Foregrounded** - When app returns to foreground
- **Session Started** - When new session begins
- **Session Ended** - When session expires (30 min timeout)

## Event Schema

Each event includes:

```swift
{
    id: String              // Unique event ID
    name: String            // Event name
    properties: [String: Any] // Custom properties
    timestamp: Int64        // Unix timestamp (milliseconds)
    userId: String          // User or anonymous ID
    anonymousId: String     // Persistent anonymous ID
    sessionId: String       // Current session ID
    schemaVersion: String   // Schema version
    context: {
        app: { name, version, build, namespace },
        device: { id, manufacturer, model, name, type, brand },
        os: { name, version },
        screen: { width, height, density },
        locale: String,
        timezone: String,
        environment: "dev" | "prod"
    }
}
```

## Best Practices

### 1. Initialize Early

Initialize in your app's entry point:

```swift
@main
struct MyApp: App {
    init() {
        Task {
            await Axyle.shared.initialize(apiKey: "your-key")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### 2. Use Descriptive Event Names

```swift
// Good
await Axyle.shared.track("Checkout Completed", properties: [...])

// Avoid
await Axyle.shared.track("click", properties: [...])
```

### 3. Keep Properties Simple

Use primitive types (String, Int, Double, Bool) for properties:

```swift
// Good
await Axyle.shared.track("Item Added", properties: [
    "itemId": "123",
    "price": 29.99,
    "quantity": 2
])
```

### 4. Flush Before Critical Actions

```swift
func logout() async {
    await Axyle.shared.flush()
    await Axyle.shared.reset()
    // ... logout logic
}
```

### 5. Respect User Privacy

```swift
// Provide opt-out in settings
func handleOptOut(_ optedOut: Bool) async {
    if optedOut {
        await Axyle.shared.optOut()
    } else {
        await Axyle.shared.optIn()
    }
}
```

## Troubleshooting

### Events Not Sending

1. Check API key is correct
2. Enable debug mode: `debug: true`
3. Check network connectivity
4. Verify baseUrl is correct

### Thread Safety

All SDK methods are thread-safe and can be called from any thread. The SDK uses async/await for all operations.

## Requirements

- iOS 13.0+ / macOS 10.15+ / watchOS 6.0+ / tvOS 13.0+
- Swift 5.9+

## License

MIT

## Support

For issues and questions:

- GitHub Issues: [github.com/khushxxl/axyle-ios-sdk/issues](https://github.com/khushxxl/axyle-ios-sdk/issues)
- Repository: [github.com/khushxxl/axyle-ios-sdk](https://github.com/khushxxl/axyle-ios-sdk)
