//
//  BasicUsage.swift
//  Axyle Examples
//
//  Example usage of Axyle SDK
//

import Axyle
import UIKit

// Example: Initialize in AppDelegate
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Initialize the SDK
        Task {
            do {
                try await Axyle.shared.initialize(apiKey: "your-api-key-here")
            } catch {
                print("Failed to initialize Axyle: \(error.localizedDescription)")
            }
        }
        
        return true
    }
}

// Example: Track events in a view controller
class HomeViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // Track screen view
        trackScreen("Home")
    }
    
    @IBAction func signUpButtonTapped(_ sender: UIButton) {
        // Track button click
        Task {
            await Axyle.shared.track("Button Clicked", properties: [
                "button": "Sign Up",
                "screen": "Home"
            ])
        }
    }
}

// Example: User identification
class LoginViewController: UIViewController {
    func login(userId: String, email: String) {
        // Identify user after login
        Task {
            await Axyle.shared.identify(userId, traits: [
                "email": email,
                "plan": "premium"
            ])
        }
    }
    
    func logout() {
        // Reset analytics on logout
        Task {
            await Axyle.shared.flush() // Flush pending events
            await Axyle.shared.reset() // Clear user data
        }
    }
}

// Example: Track purchase
class CheckoutViewController: UIViewController {
    func completePurchase(amount: Double, productId: String) {
        Task {
            await Axyle.shared.track("Purchase Completed", properties: [
                "amount": amount,
                "currency": "USD",
                "productId": productId
            ])
        }
    }
}

// Example: Privacy controls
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

