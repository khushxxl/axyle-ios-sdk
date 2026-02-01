//
//  AxyleTests.swift
//  Axyle
//
//  Comprehensive test suite for Axyle SDK
//

import XCTest
@testable import Axyle

final class AxyleTests: XCTestCase {

    // MARK: - Setup/Teardown

    override func setUp() async throws {
        // Reset SDK state before each test
        await Axyle.shared.shutdown()
    }

    override func tearDown() async throws {
        await Axyle.shared.shutdown()
    }

    // MARK: - Initialization Tests

    func testBasicInitialization() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // SDK should be initialized without errors
        // Note: We can't directly check isInitialized as it's private
        // But we can verify it works by tracking an event
        await Axyle.shared.track("Test Event")

        let events = Axyle.shared.getSessionEvents()
        XCTAssertGreaterThan(events.count, 0, "Events should be tracked after initialization")
    }

    func testInitializationWithEmptyAPIKey() async throws {
        do {
            try await Axyle.shared.initialize(apiKey: "")
            XCTFail("Should throw error for empty API key")
        } catch {
            // Expected error
            XCTAssertTrue(true, "Correctly threw error for empty API key")
        }
    }

    func testPreventDoubleInitialization() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // Second initialization should be ignored (won't throw error, just log warning)
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // SDK should still work
        await Axyle.shared.track("Test Event")
        XCTAssertGreaterThan(Axyle.shared.getSessionEvents().count, 0)
    }

    // MARK: - Event Tracking Tests

    func testBasicEventTracking() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // Small delay to ensure initialization is complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds

        await Axyle.shared.track("Button Clicked", properties: ["button": "submit"])

        let events = Axyle.shared.getSessionEvents()
        let buttonClickEvents = events.filter { $0.name == "Button Clicked" }
        XCTAssertEqual(buttonClickEvents.count, 1, "Should have exactly 1 Button Clicked event")

        let buttonClickEvent = events.first { $0.name == "Button Clicked" }
        XCTAssertNotNil(buttonClickEvent, "Button Clicked event should exist")
        XCTAssertEqual(buttonClickEvent?.properties["button"]?.value as? String, "submit")
    }

    func testEventWithMultipleProperties() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("Product Viewed", properties: [
            "product_id": "123",
            "product_name": "Widget",
            "price": 99.99,
            "in_stock": true
        ])

        let events = Axyle.shared.getEventsByType("Product Viewed")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertEqual(event.properties["product_id"]?.value as? String, "123")
        XCTAssertEqual(event.properties["product_name"]?.value as? String, "Widget")
        XCTAssertEqual(event.properties["price"]?.value as? Double, 99.99)
        XCTAssertEqual(event.properties["in_stock"]?.value as? Bool, true)
    }

    func testInvalidEventName() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // Event with invalid characters should be ignored
        await Axyle.shared.track("Invalid@Event#Name!", properties: [:])

        let events = Axyle.shared.getEventsByType("Invalid@Event#Name!")
        XCTAssertEqual(events.count, 0, "Invalid event should not be tracked")
    }

    // MARK: - Session Analytics Tests

    func testGetSessionStats() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("Event 1")
        await Axyle.shared.track("Event 2")
        await Axyle.shared.track("Event 1")

        let stats = Axyle.shared.getSessionStats()
        XCTAssertNotNil(stats)
        XCTAssertGreaterThanOrEqual(stats!.totalEvents, 3)
        XCTAssertEqual(stats!.eventsByType["Event 1"], 2)
        XCTAssertEqual(stats!.eventsByType["Event 2"], 1)
    }

    func testGetEventsByType() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("Click")
        await Axyle.shared.track("View")
        await Axyle.shared.track("Click")
        await Axyle.shared.track("Purchase")

        let clicks = Axyle.shared.getEventsByType("Click")
        XCTAssertEqual(clicks.count, 2)

        let views = Axyle.shared.getEventsByType("View")
        XCTAssertEqual(views.count, 1)
    }

    func testSessionAnalyticsEventsByScreen() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("View", properties: ["screen": "Home"])
        await Axyle.shared.track("Click", properties: ["screen": "Home"])
        await Axyle.shared.track("View", properties: ["screen": "Profile"])

        let stats = Axyle.shared.getSessionStats()
        XCTAssertNotNil(stats)
        XCTAssertEqual(stats!.eventsByScreen["Home"], 2)
        XCTAssertEqual(stats!.eventsByScreen["Profile"], 1)
    }

    // MARK: - User Identity Tests

    func testIdentify() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.identify("user-123", traits: [
            "email": "user@example.com",
            "plan": "premium"
        ])

        let events = Axyle.shared.getEventsByType("User Identified")
        XCTAssertEqual(events.count, 1)

        let identifyEvent = events.first!
        XCTAssertEqual(identifyEvent.userId, "user-123")
        XCTAssertEqual(identifyEvent.properties["email"]?.value as? String, "user@example.com")
    }

    func testReset() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.identify("user-123")
        await Axyle.shared.reset()

        // After reset, new events should use anonymous ID
        await Axyle.shared.track("After Reset")

        let events = Axyle.shared.getEventsByType("After Reset")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertNotEqual(event.userId, "user-123")
        XCTAssertTrue(event.userId.hasPrefix("anon_"))
    }

    // MARK: - Flow Tracking Tests

    func testFlowTrackerBasic() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = FlowTracker(flowId: "onboarding", flowType: "onboarding", totalSteps: 3)

        await tracker.trackStepView(step: 1, stepName: "Welcome")
        await tracker.trackStepView(step: 2, stepName: "Profile Setup")

        let flowStartEvents = Axyle.shared.getEventsByType("Flow Started")
        XCTAssertEqual(flowStartEvents.count, 1)

        let stepViewEvents = Axyle.shared.getEventsByType("Flow Step Viewed")
        XCTAssertEqual(stepViewEvents.count, 2)
    }

    func testFlowTrackerNoDuplicates() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = FlowTracker(flowId: "test", totalSteps: 2)

        await tracker.trackStepView(step: 1, stepName: "Step 1")
        await tracker.trackStepView(step: 1, stepName: "Step 1") // Duplicate

        let stepViewEvents = Axyle.shared.getEventsByType("Flow Step Viewed")
        XCTAssertEqual(stepViewEvents.count, 1, "Duplicate step views should not be tracked")
    }

    func testFlowTrackerMemoryLeakFix() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = FlowTracker(flowId: "test", totalSteps: 2)

        await tracker.trackStepView(step: 1, stepName: "Step 1")
        await tracker.trackFlowCompleted()

        // After completion and reset, should be able to track step 1 again
        await tracker.trackStepView(step: 1, stepName: "Step 1")

        let stepViewEvents = Axyle.shared.getEventsByType("Flow Step Viewed")
        XCTAssertEqual(stepViewEvents.count, 2, "Should track step again after reset")
    }

    func testFlowTrackerCompletion() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = FlowTracker(flowId: "checkout", totalSteps: 3)

        await tracker.trackFlowCompleted(properties: ["revenue": 99.99])

        let completionEvents = Axyle.shared.getEventsByType("Flow Completed")
        XCTAssertEqual(completionEvents.count, 1)

        let event = completionEvents.first!
        XCTAssertEqual(event.properties["flow_id"]?.value as? String, "checkout")
        XCTAssertEqual(event.properties["revenue"]?.value as? Double, 99.99)
    }

    // MARK: - Feature Tracking Tests

    func testFeatureUsageTracking() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await trackFeatureUsage("share_button", properties: ["screen": "Profile"])

        let events = Axyle.shared.getEventsByType("Feature Used")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertEqual(event.properties["feature"]?.value as? String, "share_button")
        XCTAssertEqual(event.properties["screen"]?.value as? String, "Profile")
    }

    func testFeatureViewTracking() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await trackFeatureView("premium_banner")

        let events = Axyle.shared.getEventsByType("Feature Viewed")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertEqual(event.properties["feature"]?.value as? String, "premium_banner")
    }

    // MARK: - Opt-out Tests

    func testOptOut() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("Before Opt Out")
        await Axyle.shared.optOut()
        await Axyle.shared.track("After Opt Out")

        let beforeEvents = Axyle.shared.getEventsByType("Before Opt Out")
        let afterEvents = Axyle.shared.getEventsByType("After Opt Out")

        XCTAssertGreaterThan(beforeEvents.count, 0, "Events before opt-out should be tracked")
        XCTAssertEqual(afterEvents.count, 0, "Events after opt-out should not be tracked")
    }

    func testOptIn() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.optOut()
        await Axyle.shared.track("During Opt Out")
        await Axyle.shared.optIn()
        await Axyle.shared.track("After Opt In")

        let duringEvents = Axyle.shared.getEventsByType("During Opt Out")
        let afterEvents = Axyle.shared.getEventsByType("After Opt In")

        XCTAssertEqual(duringEvents.count, 0, "Events during opt-out should not be tracked")
        XCTAssertGreaterThan(afterEvents.count, 0, "Events after opt-in should be tracked")
    }

    // MARK: - Property Sanitization Tests

    func testPropertySanitization() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        await Axyle.shared.track("Test", properties: [
            "string": "hello",
            "number": 42,
            "double": 3.14,
            "bool": true,
            "array": ["a", "b", "c"],
            "dict": ["key": "value"]
        ])

        let events = Axyle.shared.getEventsByType("Test")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertEqual(event.properties["string"]?.value as? String, "hello")
        XCTAssertEqual(event.properties["number"]?.value as? Int, 42)
        XCTAssertEqual(event.properties["double"]?.value as? Double, 3.14)
        XCTAssertEqual(event.properties["bool"]?.value as? Bool, true)
        XCTAssertNotNil(event.properties["array"])
        XCTAssertNotNil(event.properties["dict"])
    }

    func testPropertyLimits() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // Test with more than 100 properties (max limit)
        var properties: EventProperties = [:]
        for i in 1...150 {
            properties["prop_\(i)"] = "value_\(i)"
        }

        await Axyle.shared.track("Test", properties: properties)

        let events = Axyle.shared.getEventsByType("Test")
        XCTAssertGreaterThan(events.count, 0, "Event should be tracked")

        guard let event = events.first else {
            XCTFail("No events found")
            return
        }

        // Should only have max 100 properties
        XCTAssertLessThanOrEqual(event.properties.count, 100)
    }

    // MARK: - Screen Tracking Tests

    func testScreenTracking() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = ScreenTracker(screenName: "Home", properties: ["tab": "main"])
        await tracker.trackScreenView()

        let events = Axyle.shared.getEventsByType("Screen Viewed")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertEqual(event.properties["screen"]?.value as? String, "Home")
        XCTAssertEqual(event.properties["tab"]?.value as? String, "main")
    }

    func testScreenTimeTracking() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        let tracker = ScreenTracker(screenName: "Article")
        await tracker.trackScreenView()

        // Simulate some time passing
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds

        await tracker.trackScreenTime()

        let events = Axyle.shared.getEventsByType("Screen Time")
        XCTAssertEqual(events.count, 1)

        let event = events.first!
        XCTAssertNotNil(event.properties["duration_ms"])
        XCTAssertNotNil(event.properties["duration_seconds"])
    }

    // MARK: - Utils Tests

    func testEventNameValidation() {
        XCTAssertTrue(isValidEventName("Button Clicked"))
        XCTAssertTrue(isValidEventName("screen_viewed"))
        XCTAssertTrue(isValidEventName("user-action"))
        XCTAssertTrue(isValidEventName("event.name"))

        XCTAssertFalse(isValidEventName(""))
        XCTAssertFalse(isValidEventName("invalid@event"))
        XCTAssertFalse(isValidEventName("invalid#event"))
        XCTAssertFalse(isValidEventName(String(repeating: "a", count: 101))) // Too long
    }

    func testBackoffCalculation() {
        let initialDelay: TimeInterval = 1.0
        let maxDelay: TimeInterval = 32.0
        let multiplier: Double = 2.0

        let delay0 = calculateBackoff(attempt: 0, initialDelay: initialDelay, maxDelay: maxDelay, multiplier: multiplier)
        XCTAssertEqual(delay0, 1.0)

        let delay1 = calculateBackoff(attempt: 1, initialDelay: initialDelay, maxDelay: maxDelay, multiplier: multiplier)
        XCTAssertEqual(delay1, 2.0)

        let delay2 = calculateBackoff(attempt: 2, initialDelay: initialDelay, maxDelay: maxDelay, multiplier: multiplier)
        XCTAssertEqual(delay2, 4.0)

        let delay10 = calculateBackoff(attempt: 10, initialDelay: initialDelay, maxDelay: maxDelay, multiplier: multiplier)
        XCTAssertEqual(delay10, 32.0) // Should be capped at maxDelay
    }

    // MARK: - Integration Tests

    func testEndToEndEventFlow() async throws {
        try await Axyle.shared.initialize(apiKey: "test_key_12345678901234567890123456789012")

        // Small delay to ensure initialization is complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds

        // Identify user FIRST before tracking events
        await Axyle.shared.identify("user-123", traits: ["plan": "premium"])

        // Now track events - they should all have the identified user ID
        await Axyle.shared.track("Screen Viewed", properties: ["screen": "Home"])
        await Axyle.shared.track("Button Clicked", properties: ["button": "cta"])
        await Axyle.shared.track("Purchase Completed", properties: ["revenue": 49.99])

        let stats = Axyle.shared.getSessionStats()
        XCTAssertNotNil(stats)
        XCTAssertGreaterThanOrEqual(stats!.totalEvents, 3, "Should have at least 3 tracked events")

        // Filter out automatic initialization events (App Opened, Session Started)
        // and only check user-tracked events
        let userTrackedEvents = Axyle.shared.getSessionEvents().filter {
            $0.name == "Screen Viewed" || $0.name == "Button Clicked" || $0.name == "Purchase Completed" || $0.name == "User Identified"
        }

        XCTAssertGreaterThanOrEqual(userTrackedEvents.count, 4, "Should have user-tracked events plus User Identified")

        // All user-tracked events after identify should have the identified user ID
        let userIds = Set(userTrackedEvents.map { $0.userId })
        XCTAssertEqual(userIds.count, 1, "All user-tracked events should have the same user ID")
        XCTAssertEqual(userIds.first!, "user-123", "User ID should be user-123")
    }
}
