//
//  FlowTrackingExample.swift
//  Axyle Examples
//
//  Examples of flow tracking usage
//

import SwiftUI
import Axyle

// MARK: - Example 1: SwiftUI View Modifier (Recommended)

struct OnboardingStep1: View {
    var body: some View {
        VStack {
            Text("Welcome to the App!")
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

struct OnboardingStep2: View {
    var body: some View {
        VStack {
            Text("Set Up Your Profile")
            Text("Step 2 of 5")
        }
        .flowTracking(
            flowId: "welcome-onboarding",
            flowType: "onboarding",
            step: 2,
            totalSteps: 5,
            stepName: "Profile Setup"
        )
    }
}

// MARK: - Example 2: Checkout Flow

struct CheckoutStep1: View {
    var body: some View {
        VStack {
            Text("Cart Review")
            Text("Step 1 of 4")
        }
        .flowTracking(
            flowId: "checkout-process",
            flowType: "checkout",
            step: 1,
            totalSteps: 4,
            stepName: "Cart Review",
            properties: ["cart_value": 99.99]
        )
    }
}

struct CheckoutStep2: View {
    var body: some View {
        VStack {
            Text("Shipping Info")
            Text("Step 2 of 4")
        }
        .flowTracking(
            flowId: "checkout-process",
            flowType: "checkout",
            step: 2,
            totalSteps: 4,
            stepName: "Shipping Info"
        )
    }
}

// MARK: - Example 3: Programmatic Flow Tracking

class OnboardingFlowManager {
    private let tracker: FlowTracker
    
    init() {
        tracker = FlowTracker(
            flowId: "programmatic-onboarding",
            flowType: "onboarding",
            totalSteps: 3
        )
    }
    
    func showStep1() async {
        await tracker.trackStepView(
            step: 1,
            stepName: "Welcome",
            properties: ["method": "programmatic"]
        )
    }
    
    func completeStep1() async {
        await tracker.trackStepCompletion(
            step: 1,
            stepName: "Welcome"
        )
    }
    
    func showStep2() async {
        await tracker.trackStepView(
            step: 2,
            stepName: "Permissions",
            properties: ["method": "programmatic"]
        )
    }
    
    func completeOnboarding() async {
        await tracker.trackFlowCompleted(
            properties: ["completed_via": "programmatic"]
        )
    }
    
    func abandonOnboarding(at step: Int) async {
        await tracker.trackFlowAbandoned(
            currentStep: step,
            stepName: "Step \(step)",
            properties: ["abandon_reason": "user_action"]
        )
    }
}

// MARK: - Example 4: Using Convenience Functions

class CheckoutFlowManager {
    func completeCheckout() async {
        await trackFlowCompleted(
            flowId: "checkout-process",
            totalSteps: 4,
            properties: [
                "flowType": "checkout",
                "order_total": 149.99,
                "payment_method": "credit_card"
            ]
        )
    }
    
    func abandonCheckout(at step: Int, stepName: String) async {
        await trackFlowAbandoned(
            flowId: "checkout-process",
            currentStep: step,
            totalSteps: 4,
            properties: [
                "flowType": "checkout",
                "stepName": stepName,
                "abandon_reason": "user_closed_app"
            ]
        )
    }
}

// MARK: - Example 5: Tutorial Flow

struct TutorialStep1: View {
    var body: some View {
        VStack {
            Text("Tutorial: Getting Started")
            Text("Step 1 of 6")
        }
        .flowTracking(
            flowId: "feature-tutorial",
            flowType: "tutorial",
            step: 1,
            totalSteps: 6,
            stepName: "Introduction",
            properties: ["feature": "dashboard"]
        )
    }
}

// MARK: - Example 6: Complete Flow with Completion Handler

struct CompleteOnboardingView: View {
    @State private var currentStep = 1
    let totalSteps = 5
    
    var body: some View {
        VStack {
            if currentStep == 1 {
                OnboardingStep1()
            } else if currentStep == 2 {
                OnboardingStep2()
            } else if currentStep == 5 {
                VStack {
                    Text("Onboarding Complete!")
                    Button("Finish") {
                        Task {
                            await trackFlowCompleted(
                                flowId: "welcome-onboarding",
                                totalSteps: totalSteps,
                                properties: ["flowType": "onboarding"]
                            )
                        }
                    }
                }
            }
            
            Button("Next") {
                if currentStep < totalSteps {
                    currentStep += 1
                }
            }
            .disabled(currentStep >= totalSteps)
        }
    }
}

