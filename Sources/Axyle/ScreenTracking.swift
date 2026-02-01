//
//  ScreenTracking.swift
//  Axyle
//
//  Enhanced screen tracking with automatic time tracking
//

import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

// MARK: - Screen Tracker Class

/// Screen tracker with automatic time tracking
/// Tracks screen views and calculates time spent on screen
public class ScreenTracker {
    private var screenStartTime: Int64?
    private let screenName: String
    private let properties: EventProperties

    /// Initialize a screen tracker
    /// - Parameters:
    ///   - screenName: Name of the screen
    ///   - properties: Additional properties to track
    public init(screenName: String, properties: EventProperties = [:]) {
        self.screenName = screenName
        self.properties = properties
    }

    /// Track screen view (call on screen appear)
    public func trackScreenView() async {
        screenStartTime = Int64(Date().timeIntervalSince1970 * 1000)

        var props = properties
        props["screen"] = screenName
        props["screen_start_time"] = screenStartTime

        await Axyle.shared.track("Screen Viewed", properties: props)
    }

    /// Track screen time (call on screen disappear)
    /// Calculates duration since trackScreenView() was called
    public func trackScreenTime() async {
        guard let startTime = screenStartTime else {
            return
        }

        let endTime = Int64(Date().timeIntervalSince1970 * 1000)
        let duration = endTime - startTime

        var props = properties
        props["screen"] = screenName
        props["duration_ms"] = duration
        props["duration_seconds"] = Int(round(Double(duration) / 1000.0))
        props["screen_start_time"] = startTime
        props["screen_end_time"] = endTime

        await Axyle.shared.track("Screen Time", properties: props)
    }
}

#if canImport(SwiftUI)
// MARK: - SwiftUI Integration

/// SwiftUI view modifier for screen tracking with automatic time tracking
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public struct ScreenTrackingModifier: ViewModifier {
    let screenName: String
    let properties: EventProperties
    let trackTime: Bool

    @State private var tracker: ScreenTracker?
    @State private var hasAppeared = false

    public func body(content: Content) -> some View {
        content
            .onAppear {
                guard !hasAppeared else { return }
                hasAppeared = true

                tracker = ScreenTracker(screenName: screenName, properties: properties)
                Task {
                    await tracker?.trackScreenView()
                }
            }
            .onDisappear {
                guard trackTime, hasAppeared else { return }

                Task {
                    await tracker?.trackScreenTime()
                }
            }
    }
}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension View {
    /// Track screen views with optional automatic time tracking
    ///
    /// Example:
    /// ```swift
    /// struct HomeView: View {
    ///     var body: some View {
    ///         Text("Home")
    ///             .trackScreen("Home", trackTime: true)
    ///     }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - screenName: Name of the screen
    ///   - properties: Additional properties to track
    ///   - trackTime: Whether to track screen time on disappear (default: true)
    public func trackScreen(
        _ screenName: String,
        properties: EventProperties = [:],
        trackTime: Bool = true
    ) -> some View {
        modifier(ScreenTrackingModifier(
            screenName: screenName,
            properties: properties,
            trackTime: trackTime
        ))
    }
}
#endif
