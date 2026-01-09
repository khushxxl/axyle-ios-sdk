//
//  HomeScreen.swift
//  SwiftAnalyticsTestApp
//
//  Example screen for testing screen tracking
//

import SwiftUI
import SwiftAnalytics

struct HomeScreen: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Home Screen")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("This screen is automatically tracked when it appears")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
            
            Button("Track Button Click") {
                Task {
                    await SwiftAnalytics.shared.track("Button Clicked", properties: [
                        "button": "Home Screen Button",
                        "screen": "Home"
                    ])
                }
            }
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(8)
            .padding()
            
            Spacer()
        }
        .padding()
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Track screen view
            trackScreen("Home")
        }
    }
}

