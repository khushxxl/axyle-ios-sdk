//
//  FeatureTracking.swift
//  Axyle
//
//  Feature usage and discovery tracking helpers
//

import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

// MARK: - Feature Tracking Functions

/// Track when a feature is used
/// Use this to track feature adoption and usage patterns
///
/// Example:
/// ```swift
/// await trackFeatureUsage("share_button", properties: ["source": "profile"])
/// ```
public func trackFeatureUsage(
    _ featureName: String,
    properties: EventProperties = [:]
) async {
    var props = properties
    props["feature"] = featureName
    await Axyle.shared.track("Feature Used", properties: props)
}

/// Track when a feature is viewed/discovered
/// Use this to track feature discovery and visibility
///
/// Example:
/// ```swift
/// await trackFeatureView("premium_banner", properties: ["screen": "home"])
/// ```
public func trackFeatureView(
    _ featureName: String,
    properties: EventProperties = [:]
) async {
    var props = properties
    props["feature"] = featureName
    await Axyle.shared.track("Feature Viewed", properties: props)
}

/// Track feature usage with detailed context
/// Provides more granular tracking with category, action, and value
///
/// Example:
/// ```swift
/// await trackFeatureUsageWithContext(
///     "photo_editor",
///     category: "media",
///     action: "apply_filter",
///     value: "vintage",
///     screen: "editor"
/// )
/// ```
public func trackFeatureUsageWithContext(
    _ featureName: String,
    category: String? = nil,
    action: String? = nil,
    value: Any? = nil,
    screen: String? = nil,
    properties: EventProperties = [:]
) async {
    var props = properties
    props["feature"] = featureName

    if let category = category { props["feature_category"] = category }
    if let action = action { props["feature_action"] = action }
    if let value = value { props["feature_value"] = value }
    if let screen = screen { props["screen"] = screen }

    await Axyle.shared.track("Feature Used", properties: props)
}

#if canImport(SwiftUI)
// MARK: - SwiftUI Integration

/// SwiftUI view modifier for tracking feature views
/// Automatically tracks when a feature view appears on screen
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public struct FeatureViewTrackingModifier: ViewModifier {
    let featureName: String
    let properties: EventProperties
    @State private var hasTracked = false

    public func body(content: Content) -> some View {
        content.onAppear {
            guard !hasTracked else { return }
            hasTracked = true
            Task {
                await trackFeatureView(featureName, properties: properties)
            }
        }
    }
}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension View {
    /// Track when a feature view appears
    /// Only tracks once per view lifecycle
    ///
    /// Example:
    /// ```swift
    /// PremiumBannerView()
    ///     .trackFeatureView("premium_banner", properties: ["screen": "home"])
    /// ```
    public func trackFeatureView(
        _ featureName: String,
        properties: EventProperties = [:]
    ) -> some View {
        modifier(FeatureViewTrackingModifier(
            featureName: featureName,
            properties: properties
        ))
    }
}
#endif
