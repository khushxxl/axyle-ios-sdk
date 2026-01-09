# Axyle SDK - Complete Usage Guide

This guide provides comprehensive instructions on how to integrate and use the Axyle SDK in your iOS, macOS, watchOS, or tvOS applications.

## Table of Contents

1. [Installation](#installation)
2. [Quick Start](#quick-start)
3. [Initialization](#initialization)
4. [Tracking Events](#tracking-events)
5. [User Identification](#user-identification)
6. [Screen Tracking](#screen-tracking)
7. [Flow Tracking](#flow-tracking)
8. [Privacy & Compliance](#privacy--compliance)
9. [Advanced Configuration](#advanced-configuration)
10. [Best Practices](#best-practices)
11. [Troubleshooting](#troubleshooting)

## Installation

### Swift Package Manager

#### Option 1: Xcode UI

1. Open your Xcode project
2. Go to **File → Add Packages...**
3. Enter the repository URL: `https://github.com/khushxxl/axyle-ios-sdk`
4. Select the version (e.g., `1.0.0`)
5. Add to your target

#### Option 2: Package.swift

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/khushxxl/axyle-ios-sdk", from: "1.0.0")
]
```

#### Option 3: Local Development

For local development, you can add the package directly:

1. In Xcode: **File → Add Packages...**
2. Click **Add Local...**
3. Select the `swift-sdk` directory

## Quick Start

### Step 1: Get Your API Key

1. Get your API key from your Axyle dashboard
2. Create a new project
3. Copy your API key from the project settings

### Step 2: Initialize the SDK

In your app's entry point (AppDelegate, SceneDelegate, or SwiftUI App):

```swift
import Axyle

@main
struct MyApp: App {
    init() {
        Task {
            do {
                try await Axyle.shared.initialize(apiKey: "your-api-key-here")
            } catch {
                print("Failed to initialize Axyle: \(error.localizedDescription)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

### Step 3: Track Your First Event

```swift
Task {
    await Axyle.shared.track("App Launched", properties: [
        "source": "organic"
    ])
}
```

## Initialization

### Basic Initialization

```swift
try await Axyle.shared.initialize(apiKey: "your-api-key")
```

### Advanced Initialization

```swift
let config = AxyleConfig(
    apiKey: "your-api-key",
    userId: "user-123",              // Optional: Pre-identify user
    environment: "prod",              // "dev" | "prod" | "staging"
    debug: false,                    // Enable debug logging
    maxQueueSize: 100,               // Max events before auto-flush
    flushInterval: 10.0,             // Auto-flush interval (seconds)
    sessionTimeout: 30 * 60,        // Session timeout (30 minutes)
    baseUrl: "https://api.axyle.com" // Optional: Custom endpoint
)

try await Axyle.shared.initialize(config: config)
```

### Configuration Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `apiKey` | String | Required | Your Axyle API key |
| `userId` | String? | `nil` | Pre-identify user on initialization |
| `environment` | String | `"prod"` | Environment: `"dev"`, `"prod"`, or `"staging"` |
| `debug` | Bool | `false` | Enable debug logging to console |
| `maxQueueSize` | Int | `100` | Maximum events in queue before auto-flush |
| `flushInterval` | TimeInterval | `10.0` | Seconds between automatic flushes |
| `sessionTimeout` | TimeInterval | `1800` | Session timeout in seconds (30 minutes) |
| `baseUrl` | String | Production URL | Custom API endpoint (optional) |

## Tracking Events

### Basic Event Tracking

```swift
await Axyle.shared.track("Button Clicked", properties: [
    "button": "Sign Up",
    "screen": "Home"
])
```

### Event Properties

Properties can include:
- **Strings**: `"value"`
- **Numbers**: `123`, `45.67`
- **Booleans**: `true`, `false`
- **Arrays**: `["item1", "item2"]`
- **Dictionaries**: `["key": "value"]`

```swift
await Axyle.shared.track("Purchase Completed", properties: [
    "amount": 29.99,
    "currency": "USD",
    "productId": "premium-plan",
    "items": ["item1", "item2"],
    "metadata": [
        "source": "web",
        "campaign": "summer-sale"
    ]
])
```

### Common Event Examples

#### E-commerce

```swift
// Product viewed
await Axyle.shared.track("Product Viewed", properties: [
    "productId": "12345",
    "productName": "Widget Pro",
    "price": 99.99,
    "category": "Electronics"
])

// Add to cart
await Axyle.shared.track("Product Added to Cart", properties: [
    "productId": "12345",
    "quantity": 2,
    "price": 99.99
])

// Purchase completed
await Axyle.shared.track("Purchase Completed", properties: [
    "orderId": "ORD-12345",
    "total": 199.98,
    "currency": "USD",
    "paymentMethod": "credit_card"
])
```

#### User Actions

```swift
// Search
await Axyle.shared.track("Search Performed", properties: [
    "query": "swift tutorial",
    "resultsCount": 42
])

// Video watched
await Axyle.shared.track("Video Watched", properties: [
    "videoId": "abc123",
    "duration": 120,
    "quality": "HD"
])

// Article read
await Axyle.shared.track("Article Read", properties: [
    "articleId": "article-123",
    "title": "Getting Started with Swift",
    "readTime": 300
])
```

## User Identification

### Identify Users

Call `identify()` when a user logs in or when you have user information:

```swift
await Axyle.shared.identify("user-123", traits: [
    "email": "user@example.com",
    "name": "John Doe",
    "plan": "premium",
    "signupDate": "2024-01-01",
    "subscriptionStatus": "active"
])
```

### User Traits

Common traits to track:
- `email` - User email address
- `name` - User's full name
- `plan` - Subscription plan
- `signupDate` - When user signed up
- `subscriptionStatus` - Current subscription status
- `age` - User age (if applicable)
- `country` - User's country

### Reset on Logout

```swift
func logout() async {
    // Flush pending events
    await Axyle.shared.flush()
    
    // Clear user data
    await Axyle.shared.reset()
    
    // Your logout logic here
}
```

## Screen Tracking

### Manual Screen Tracking

#### UIKit

```swift
import Axyle

class HomeViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackScreen("Home")
    }
}

class ProfileViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        trackScreen("Profile", properties: [
            "userId": currentUser.id,
            "tab": "settings"
        ])
    }
}
```

#### SwiftUI

```swift
import Axyle
import SwiftUI

struct HomeView: View {
    var body: some View {
        Text("Home")
            .onAppear {
                trackScreen("Home")
            }
    }
}
```

### Automatic Screen Tracking

The SDK automatically tracks:
- **App Opened** - When app launches
- **App Backgrounded** - When app goes to background
- **App Foregrounded** - When app returns to foreground

## Flow Tracking

Flow tracking helps you understand user journeys through multi-step processes like onboarding, checkout, or tutorials.

### SwiftUI View Modifier (Recommended)

```swift
import Axyle
import SwiftUI

struct OnboardingStep1: View {
    var body: some View {
        VStack {
            Text("Welcome!")
            Text("Step 1 of 5")
        }
        .flowTracking(
            flowId: "welcome-onboarding",
            flowType: "onboarding",
            step: 1,
            totalSteps: 5,
            stepName: "Welcome",
            properties: ["source": "app_launch"]
        )
    }
}
```

### Programmatic Flow Tracking

```swift
class OnboardingManager {
    private let tracker = FlowTracker(
        flowId: "onboarding",
        flowType: "onboarding",
        totalSteps: 5
    )
    
    func showStep(step: Int, stepName: String) async {
        await tracker.trackStepView(
            step: step,
            stepName: stepName
        )
    }
    
    func completeStep(step: Int, stepName: String) async {
        await tracker.trackStepCompletion(
            step: step,
            stepName: stepName
        )
    }
    
    func completeOnboarding() async {
        await tracker.trackFlowCompleted()
    }
    
    func abandonOnboarding(at step: Int) async {
        await tracker.trackFlowAbandoned(
            currentStep: step,
            stepName: "Step \(step)"
        )
    }
}
```

### Flow Events Tracked

- **Flow Started** - When flow begins
- **Flow Step Viewed** - When user views a step
- **Flow Step Completed** - When user completes a step
- **Flow Step Exited** - When user leaves a step (potential drop-off)
- **Flow Completed** - When user completes entire flow
- **Flow Abandoned** - When user abandons flow

## Privacy & Compliance

### Opt-Out

Allow users to opt out of tracking:

```swift
class SettingsViewController: UIViewController {
    @IBAction func toggleAnalytics(_ sender: UISwitch) {
        Task {
            if sender.isOn {
                await Axyle.shared.optIn()
            } else {
                await Axyle.shared.optOut()
            }
        }
    }
}
```

### Delete User Data

Handle GDPR/CCPA deletion requests:

```swift
func handleDataDeletionRequest(userId: String) async {
    await Axyle.shared.deleteUser(userId)
    // Show confirmation to user
}
```

### Privacy Best Practices

1. **Show Privacy Policy**: Always show your privacy policy before tracking
2. **Opt-Out Option**: Provide clear opt-out mechanism in settings
3. **Data Deletion**: Implement data deletion for compliance
4. **Minimal Data**: Only track necessary data, avoid PII when possible
5. **Transparency**: Be transparent about what data you collect

## Advanced Configuration

### Custom API Endpoint

```swift
let config = AxyleConfig(
    apiKey: "your-api-key",
    baseUrl: "https://custom-api.example.com"
)
```

### Environment-Specific Configuration

```swift
#if DEBUG
let config = AxyleConfig(
    apiKey: "dev-api-key",
    environment: "dev",
    debug: true
)
#else
let config = AxyleConfig(
    apiKey: "prod-api-key",
    environment: "prod",
    debug: false
)
#endif

try await Axyle.shared.initialize(config: config)
```

### Manual Flush

Force immediate event sending:

```swift
// Before app termination
func applicationWillTerminate(_ application: UIApplication) {
    Task {
        await Axyle.shared.flush()
    }
}

// Before logout
func logout() async {
    await Axyle.shared.flush()
    await Axyle.shared.reset()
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
}
```

### 2. Use Descriptive Event Names

```swift
// ✅ Good
await Axyle.shared.track("Checkout Completed", properties: [...])

// ❌ Bad
await Axyle.shared.track("click", properties: [...])
```

### 3. Consistent Property Names

Use consistent naming conventions:

```swift
// ✅ Good - snake_case
await Axyle.shared.track("Purchase Completed", properties: [
    "product_id": "123",
    "order_total": 99.99
])

// ❌ Bad - inconsistent
await Axyle.shared.track("Purchase Completed", properties: [
    "productId": "123",  // camelCase
    "order_total": 99.99 // snake_case
])
```

### 4. Track Important User Actions

Track key conversion events:
- Sign ups
- Purchases
- Subscriptions
- Feature usage
- Content engagement

### 5. Don't Over-Track

Avoid tracking every single interaction. Focus on:
- Business-critical events
- User journey milestones
- Conversion events
- Error scenarios

### 6. Handle Errors Gracefully

```swift
func trackPurchase(order: Order) {
    Task {
        do {
            await Axyle.shared.track("Purchase Completed", properties: [
                "orderId": order.id,
                "total": order.total
            ])
        } catch {
            // Log error but don't block user flow
            print("Failed to track purchase: \(error)")
        }
    }
}
```

## Troubleshooting

### Events Not Sending

1. **Check API Key**: Verify your API key is correct
2. **Enable Debug Mode**: Set `debug: true` in config
3. **Check Network**: Ensure device has internet connection
4. **Verify Base URL**: Check that `baseUrl` is correct
5. **Check Opt-Out Status**: Ensure user hasn't opted out

### Debug Mode

Enable debug logging:

```swift
let config = AxyleConfig(
    apiKey: "your-api-key",
    debug: true  // Enable debug logs
)
```

Debug logs will show:
- SDK initialization status
- Events being tracked
- Queue operations
- Network requests
- Errors and warnings

### Common Issues

#### "SDK not initialized"

**Solution**: Make sure you call `initialize()` before tracking events:

```swift
Task {
    try await Axyle.shared.initialize(apiKey: "your-key")
    // Now you can track events
    await Axyle.shared.track("Event")
}
```

#### Events Queue Full

**Solution**: Reduce `maxQueueSize` or increase `flushInterval`:

```swift
let config = AxyleConfig(
    apiKey: "your-api-key",
    maxQueueSize: 50,      // Reduce queue size
    flushInterval: 5.0     // Flush more frequently
)
```

#### Thread Safety

All SDK methods are thread-safe and can be called from any thread. The SDK uses async/await for all operations.

## Support

- **GitHub Repository**: [github.com/khushxxl/axyle-ios-sdk](https://github.com/khushxxl/axyle-ios-sdk)
- **GitHub Issues**: [github.com/khushxxl/axyle-ios-sdk/issues](https://github.com/khushxxl/axyle-ios-sdk/issues)

## License

MIT License - See LICENSE file for details

