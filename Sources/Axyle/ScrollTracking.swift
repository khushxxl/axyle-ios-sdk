//
//  ScrollTracking.swift
//  Axyle
//
//  Scroll depth tracking for content engagement analytics
//

import Foundation
#if os(iOS) || os(tvOS)
import UIKit
#endif

#if os(iOS) || os(tvOS)
// MARK: - UIKit Scroll Tracker

/// Scroll depth tracker for UIScrollView
/// Tracks scroll milestones (25%, 50%, 75%, 100%) to measure content engagement
///
/// Example:
/// ```swift
/// let tracker = ScrollTracker(screenName: "Article")
/// scrollView.delegate = tracker
/// ```
public class ScrollTracker: NSObject, UIScrollViewDelegate {
    private let screenName: String
    private let properties: EventProperties
    private let thresholds: [Int]
    private let minScrollDistance: CGFloat

    private var trackedThresholds = Set<Int>()
    private var lastScrollY: CGFloat = 0

    /// Initialize scroll tracker
    /// - Parameters:
    ///   - screenName: Name of the screen being tracked
    ///   - properties: Additional properties to include in events
    ///   - thresholds: Scroll depth thresholds to track (default: [25, 50, 75, 100])
    ///   - minScrollDistance: Minimum scroll distance before tracking (default: 100 points)
    public init(
        screenName: String,
        properties: EventProperties = [:],
        thresholds: [Int] = [25, 50, 75, 100],
        minScrollDistance: CGFloat = 100
    ) {
        self.screenName = screenName
        self.properties = properties
        self.thresholds = thresholds
        self.minScrollDistance = minScrollDistance
        super.init()
    }

    /// UIScrollViewDelegate method - automatically called on scroll
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let scrollY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let scrollViewHeight = scrollView.frame.height

        let maxScroll = max(0, contentHeight - scrollViewHeight)
        guard maxScroll > 0 else { return }

        let scrollPercentage = Int((scrollY / maxScroll) * 100)
        let scrollDistance = abs(scrollY - lastScrollY)

        guard scrollDistance >= minScrollDistance else { return }

        lastScrollY = scrollY

        // Track threshold milestones
        for threshold in thresholds {
            if scrollPercentage >= threshold && !trackedThresholds.contains(threshold) {
                trackedThresholds.insert(threshold)

                Task {
                    var props = self.properties
                    props["screen"] = self.screenName
                    props["scroll_percentage"] = scrollPercentage
                    props["scroll_threshold"] = threshold
                    props["scroll_y"] = Int(scrollY)
                    props["content_height"] = Int(contentHeight)
                    props["viewport_height"] = Int(scrollViewHeight)

                    await Axyle.shared.track("Scroll Depth", properties: props)
                }
            }
        }
    }

    /// Reset tracking state
    /// Call this when the screen is reused or content changes
    public func reset() {
        trackedThresholds.removeAll()
        lastScrollY = 0
    }
}
#endif

#if canImport(SwiftUI)
import SwiftUI

// MARK: - SwiftUI ScrollView Tracking

/// Preference key for tracking scroll offset in SwiftUI
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public struct ScrollOffsetPreferenceKey: PreferenceKey {
    public static var defaultValue: CGFloat = 0

    public static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// SwiftUI scroll tracking view modifier
/// Note: SwiftUI scroll tracking requires GeometryReader and is more complex
/// For production use, consider using UIScrollView with ScrollTracker for better performance
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public struct SwiftUIScrollTrackingModifier: ViewModifier {
    let screenName: String
    let properties: EventProperties
    let thresholds: [Int]

    @State private var trackedThresholds = Set<Int>()

    public func body(content: Content) -> some View {
        GeometryReader { geometry in
            content
                .background(
                    GeometryReader { contentGeometry in
                        Color.clear.preference(
                            key: ScrollOffsetPreferenceKey.self,
                            value: contentGeometry.frame(in: .named("scroll")).minY
                        )
                    }
                )
                .onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                    let scrollPercentage = calculateScrollPercentage(
                        offset: offset,
                        viewHeight: geometry.size.height
                    )

                    trackThresholds(scrollPercentage: scrollPercentage)
                }
        }
    }

    private func calculateScrollPercentage(offset: CGFloat, viewHeight: CGFloat) -> Int {
        let scrolled = abs(offset)
        let total = viewHeight
        return Int((scrolled / total) * 100)
    }

    private func trackThresholds(scrollPercentage: Int) {
        for threshold in thresholds {
            if scrollPercentage >= threshold && !trackedThresholds.contains(threshold) {
                trackedThresholds.insert(threshold)

                Task {
                    var props = properties
                    props["screen"] = screenName
                    props["scroll_percentage"] = scrollPercentage
                    props["scroll_threshold"] = threshold

                    await Axyle.shared.track("Scroll Depth", properties: props)
                }
            }
        }
    }
}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension View {
    /// Track scroll depth in SwiftUI ScrollView
    /// Note: Requires wrapping content in ScrollView with coordinateSpace
    ///
    /// Example:
    /// ```swift
    /// ScrollView {
    ///     VStack {
    ///         // content
    ///     }
    ///     .trackScrollDepth("Article", thresholds: [25, 50, 75, 100])
    /// }
    /// .coordinateSpace(name: "scroll")
    /// ```
    public func trackScrollDepth(
        _ screenName: String,
        properties: EventProperties = [:],
        thresholds: [Int] = [25, 50, 75, 100]
    ) -> some View {
        modifier(SwiftUIScrollTrackingModifier(
            screenName: screenName,
            properties: properties,
            thresholds: thresholds
        ))
    }
}
#endif
