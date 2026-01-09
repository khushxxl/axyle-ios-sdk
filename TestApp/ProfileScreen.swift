//
//  ProfileScreen.swift
//  SwiftAnalyticsTestApp
//
//  Example screen for testing screen tracking with properties
//

import SwiftUI
import SwiftAnalytics

struct ProfileScreen: View {
    @State private var userId = "user-123"
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Profile Screen")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("This screen is tracked with additional properties")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
            
            VStack(alignment: .leading, spacing: 12) {
                Text("User ID: \(userId)")
                    .font(.headline)
                
                Button("Update User ID") {
                    userId = "user-\(Int.random(in: 1000...9999))"
                    Task {
                        await SwiftAnalytics.shared.identify(userId, traits: [
                            "screen": "Profile"
                        ])
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Track screen view with properties
            trackScreen("Profile", properties: [
                "userId": userId,
                "section": "main"
            ])
        }
    }
}

