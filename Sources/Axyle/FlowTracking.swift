//
//  FlowTracking.swift
//  Axyle
//
//  Flow tracking for multi-step user journeys (onboarding, checkout, tutorials, etc.)
//

import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Options for flow tracking
public struct FlowTrackingOptions {
    /// Flow identifier (e.g., 'onboarding', 'checkout', 'tutorial')
    public let flowId: String
    /// Flow type/category (e.g., 'onboarding', 'checkout', 'tutorial', 'feature-discovery')
    public let flowType: String
    /// Current step/screen in the flow
    public let step: Int
    /// Total number of steps in the flow
    public let totalSteps: Int
    /// Step/screen name
    public let stepName: String
    /// Additional properties to track
    public let properties: EventProperties
    
    public init(
        flowId: String,
        flowType: String = "custom",
        step: Int,
        totalSteps: Int,
        stepName: String,
        properties: EventProperties = [:]
    ) {
        self.flowId = flowId
        self.flowType = flowType
        self.step = step
        self.totalSteps = totalSteps
        self.stepName = stepName
        self.properties = properties
    }
}

/// Flow tracker class to manage flow state and tracking
public class FlowTracker {
    private let flowId: String
    private let flowType: String
    private let totalSteps: Int
    private var flowStartTime: Int64?
    private var stepStartTimes: [Int: Int64] = [:]
    private var trackedSteps: Set<Int> = []
    private let logger: Logger
    
    public init(flowId: String, flowType: String = "custom", totalSteps: Int, logger: Logger? = nil) {
        self.flowId = flowId
        self.flowType = flowType
        self.totalSteps = totalSteps
        // Use provided logger or create a default one (non-debug by default)
        self.logger = logger ?? Logger(debug: false)
    }
    
    /// Track flow start (called automatically on first step)
    public func trackFlowStart(properties: EventProperties = [:]) async {
        guard flowStartTime == nil else {
            logger.log("Flow already started, skipping")
            return
        }
        
        let startTime = Int64(Date().timeIntervalSince1970 * 1000)
        flowStartTime = startTime
        
        var flowStartProps: EventProperties = [
            "flow_id": flowId,
            "flow_type": flowType,
            "flow_start_time": startTime,
            "total_steps": totalSteps
        ]
        
        // Merge with additional properties
        for (key, value) in properties {
            flowStartProps[key] = value
        }
        
        logger.log("🚀 Flow Started: \(flowId)")
        await Axyle.shared.track("Flow Started", properties: flowStartProps)
    }
    
    /// Track step view
    public func trackStepView(step: Int, stepName: String, properties: EventProperties = [:]) async {
        // Validate step
        guard step >= 1 && step <= totalSteps else {
            logger.warn("Invalid step: \(step), must be between 1 and \(totalSteps)")
            return
        }
        
        // Track flow start on first step
        if step == 1 && flowStartTime == nil {
            await trackFlowStart(properties: properties)
        }
        
        // Skip if already tracked (prevent duplicate tracking)
        guard !trackedSteps.contains(step) else {
            logger.log("⚠️ Step \(step) already tracked, skipping duplicate view")
            return
        }
        
        let startTime = Int64(Date().timeIntervalSince1970 * 1000)
        stepStartTimes[step] = startTime
        trackedSteps.insert(step)
        
        let progressPercentage = Int(round(Double(step) / Double(totalSteps) * 100))
        
        var stepViewProps: EventProperties = [
            "flow_id": flowId,
            "flow_type": flowType,
            "step": step,
            "step_name": stepName,
            "total_steps": totalSteps,
            "step_start_time": startTime,
            "progress_percentage": progressPercentage
        ]
        
        // Merge with additional properties
        for (key, value) in properties {
            stepViewProps[key] = value
        }
        
        logger.log("👁️ Step Viewed: \(stepName) (\(step)/\(totalSteps))")
        await Axyle.shared.track("Flow Step Viewed", properties: stepViewProps)
    }
    
    /// Track step completion and potential drop-off
    public func trackStepCompletion(step: Int, stepName: String, properties: EventProperties = [:]) async {
        guard let stepStartTime = stepStartTimes[step] else {
            logger.warn("⚠️ Step start time was null for step \(step), skipping completion tracking")
            return
        }
        
        let endTime = Int64(Date().timeIntervalSince1970 * 1000)
        let stepDuration = endTime - stepStartTime
        let progressPercentage = Int(round(Double(step) / Double(totalSteps) * 100))
        
        // Track step completion
        var stepCompleteProps: EventProperties = [
            "flow_id": flowId,
            "flow_type": flowType,
            "step": step,
            "step_name": stepName,
            "step_duration_ms": stepDuration,
            "step_duration_seconds": Int(round(Double(stepDuration) / 1000.0)),
            "progress_percentage": progressPercentage
        ]
        
        // Merge with additional properties
        for (key, value) in properties {
            stepCompleteProps[key] = value
        }
        
        logger.log("✅ Step Completed: \(stepName) (duration: \(stepDuration)ms)")
        await Axyle.shared.track("Flow Step Completed", properties: stepCompleteProps)
        
        // If not the last step, track potential drop-off
        if step < totalSteps {
            var stepExitProps: EventProperties = [
                "flow_id": flowId,
                "flow_type": flowType,
                "step": step,
                "step_name": stepName,
                "next_step": step + 1,
                "is_drop_off": true, // Will be updated if user continues
                "step_duration_ms": stepDuration
            ]
            
            // Merge with additional properties
            for (key, value) in properties {
                stepExitProps[key] = value
            }
            
            logger.log("🚪 Step Exited (potential drop-off): \(stepName)")
            await Axyle.shared.track("Flow Step Exited", properties: stepExitProps)
        } else {
            logger.log("ℹ️ Last step completed, no exit event needed")
        }
    }
    
    /// Track flow completion
    public func trackFlowCompleted(properties: EventProperties = [:]) async {
        let completionTime = Int64(Date().timeIntervalSince1970 * 1000)

        var completionProps: EventProperties = [
            "flow_id": flowId,
            "flow_type": flowType,
            "total_steps": totalSteps,
            "completed_at": completionTime
        ]

        // Merge with additional properties
        for (key, value) in properties {
            completionProps[key] = value
        }

        logger.log("🎉 Flow Completed: \(flowId)")
        await Axyle.shared.track("Flow Completed", properties: completionProps)

        // Clear tracking state to prevent memory leak
        resetTracking()
    }
    
    /// Track flow abandonment
    public func trackFlowAbandoned(currentStep: Int, stepName: String? = nil, properties: EventProperties = [:]) async {
        let abandonTime = Int64(Date().timeIntervalSince1970 * 1000)
        let progressPercentage = Int(round(Double(currentStep) / Double(totalSteps) * 100))

        var abandonProps: EventProperties = [
            "flow_id": flowId,
            "flow_type": flowType,
            "abandoned_at_step": currentStep,
            "abandoned_step_name": stepName ?? "Step \(currentStep)",
            "total_steps": totalSteps,
            "progress_percentage": progressPercentage,
            "abandoned_at": abandonTime
        ]

        // Merge with additional properties
        for (key, value) in properties {
            abandonProps[key] = value
        }

        logger.log("❌ Flow Abandoned: \(flowId) at step \(currentStep)")
        await Axyle.shared.track("Flow Abandoned", properties: abandonProps)

        // Clear tracking state to prevent memory leak
        resetTracking()
    }

    /// Reset tracking state (clears tracked steps and start times)
    /// This prevents memory leaks in long-running apps
    public func resetTracking() {
        trackedSteps.removeAll()
        stepStartTimes.removeAll()
        flowStartTime = nil
    }
}

// MARK: - Convenience Functions

/// Track flow completion
/// Call this when user completes the entire flow
///
/// Example:
/// ```swift
/// await trackFlowCompleted(flowId: "welcome-onboarding", totalSteps: 5, properties: ["flowType": "onboarding"])
/// ```
public func trackFlowCompleted(
    flowId: String,
    totalSteps: Int,
    properties: EventProperties = [:]
) async {
    let completionTime = Int64(Date().timeIntervalSince1970 * 1000)
    
    var completionProps: EventProperties = [
        "flow_id": flowId,
        "flow_type": properties["flowType"] as? String ?? "custom",
        "total_steps": totalSteps,
        "completed_at": completionTime
    ]
    
    // Merge with additional properties
    for (key, value) in properties {
        completionProps[key] = value
    }
    
    await Axyle.shared.track("Flow Completed", properties: completionProps)
}

/// Track flow abandonment
/// Call this when user explicitly exits a flow
///
/// Example:
/// ```swift
/// await trackFlowAbandoned(
///     flowId: "checkout-process",
///     currentStep: 2,
///     totalSteps: 4,
///     properties: ["flowType": "checkout", "stepName": "Shipping Info"]
/// )
/// ```
public func trackFlowAbandoned(
    flowId: String,
    currentStep: Int,
    totalSteps: Int,
    properties: EventProperties = [:]
) async {
    let abandonTime = Int64(Date().timeIntervalSince1970 * 1000)
    let progressPercentage = Int(round(Double(currentStep) / Double(totalSteps) * 100))
    
    var abandonProps: EventProperties = [
        "flow_id": flowId,
        "flow_type": properties["flowType"] as? String ?? "custom",
        "abandoned_at_step": currentStep,
        "abandoned_step_name": properties["stepName"] as? String ?? "Step \(currentStep)",
        "total_steps": totalSteps,
        "progress_percentage": progressPercentage,
        "abandoned_at": abandonTime
    ]
    
    // Merge with additional properties
    for (key, value) in properties {
        abandonProps[key] = value
    }
    
    await Axyle.shared.track("Flow Abandoned", properties: abandonProps)
}

#if canImport(SwiftUI)
// MARK: - SwiftUI View Modifier

/// SwiftUI view modifier for flow tracking
/// Automatically tracks step views and completions
///
/// Example:
/// ```swift
/// struct OnboardingStep1: View {
///     var body: some View {
///         Text("Welcome")
///             .flowTracking(
///                 flowId: "welcome-onboarding",
///                 flowType: "onboarding",
///                 step: 1,
///                 totalSteps: 5,
///                 stepName: "Welcome"
///             )
///     }
/// }
/// ```
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
struct FlowTrackingModifier: ViewModifier {
    let options: FlowTrackingOptions
    @State private var tracker: FlowTracker?
    @State private var hasAppeared = false
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                guard !hasAppeared else { return }
                hasAppeared = true
                
                // Create tracker if needed
                if tracker == nil {
                    tracker = FlowTracker(
                        flowId: options.flowId,
                        flowType: options.flowType,
                        totalSteps: options.totalSteps
                    )
                }
                
                // Track step view
                Task {
                    await tracker?.trackStepView(
                        step: options.step,
                        stepName: options.stepName,
                        properties: options.properties
                    )
                }
            }
            .onDisappear {
                guard hasAppeared else { return }
                
                // Track step completion
                Task {
                    await tracker?.trackStepCompletion(
                        step: options.step,
                        stepName: options.stepName,
                        properties: options.properties
                    )
                }
            }
    }
}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension View {
    /// Add flow tracking to a SwiftUI view
    /// Automatically tracks step views on appear and step completions on disappear
    public func flowTracking(
        flowId: String,
        flowType: String = "custom",
        step: Int,
        totalSteps: Int,
        stepName: String,
        properties: EventProperties = [:]
    ) -> some View {
        modifier(FlowTrackingModifier(
            options: FlowTrackingOptions(
                flowId: flowId,
                flowType: flowType,
                step: step,
                totalSteps: totalSteps,
                stepName: stepName,
                properties: properties
            )
        ))
    }
}
#endif

