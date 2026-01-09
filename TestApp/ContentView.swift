//
//  ContentView.swift
//  SwiftAnalyticsTestApp
//
//  Main content view with test controls
//

import SwiftUI
import SwiftAnalytics

struct ContentView: View {
    @EnvironmentObject var viewModel: AnalyticsViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text("SwiftAnalytics SDK")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Test Application")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // SDK Status
                    StatusCard()
                        .environmentObject(viewModel)
                    
                    // Event Tracking Section
                    SectionView(title: "Event Tracking") {
                        VStack(spacing: 12) {
                            Button("Track Simple Event") {
                                viewModel.trackSimpleEvent()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            
                            Button("Track Event with Properties") {
                                viewModel.trackEventWithProperties()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            
                            Button("Track Purchase Event") {
                                viewModel.trackPurchaseEvent()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                    }
                    
                    // Screen Tracking Section
                    SectionView(title: "Screen Tracking") {
                        NavigationLink(destination: HomeScreen()) {
                            HStack {
                                Text("Navigate to Home Screen")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        NavigationLink(destination: ProfileScreen()) {
                            HStack {
                                Text("Navigate to Profile Screen")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    
                    // User Management Section
                    SectionView(title: "User Management") {
                        VStack(spacing: 12) {
                            Button("Identify User") {
                                viewModel.identifyUser()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            
                            Button("Reset User") {
                                viewModel.resetUser()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                    
                    // Privacy Controls Section
                    SectionView(title: "Privacy Controls") {
                        VStack(spacing: 12) {
                            Toggle("Opt Out of Tracking", isOn: Binding(
                                get: { viewModel.isOptedOut },
                                set: { newValue in
                                    viewModel.toggleOptOut(newValue)
                                }
                            ))
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                            
                            Button("Delete User Data") {
                                viewModel.deleteUserData()
                            }
                            .buttonStyle(DestructiveButtonStyle())
                        }
                    }
                    
                    // Queue Management Section
                    SectionView(title: "Queue Management") {
                        VStack(spacing: 12) {
                            Text("Queue Size: \(viewModel.queueSize)")
                                .font(.headline)
                                .padding()
                            
                            Button("Flush Events") {
                                viewModel.flushEvents()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                    }
                    
                    // Event Log Section
                    SectionView(title: "Event Log") {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(viewModel.eventLog.reversed(), id: \.id) { event in
                                    EventLogRow(event: event)
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                }
                .padding()
            }
            .navigationTitle("Analytics Test")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Supporting Views

struct StatusCard: View {
    @EnvironmentObject var viewModel: AnalyticsViewModel
    
    var body: some View {
        HStack {
            Circle()
                .fill(viewModel.isInitialized ? Color.green : Color.red)
                .frame(width: 12, height: 12)
            
            Text(viewModel.isInitialized ? "SDK Initialized" : "SDK Not Initialized")
                .font(.headline)
            
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct SectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            content
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
}

struct EventLogRow: View {
    let event: LoggedEvent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(event.name)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            if !event.properties.isEmpty {
                Text(event.properties)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(event.timestamp)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(6)
    }
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.blue)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.red)
            .cornerRadius(8)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

