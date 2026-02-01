//
//  SessionAnalyticsDashboard.swift
//  SwiftAnalyticsTestApp
//
//  Session analytics dashboard showing real-time event stats
//

import SwiftUI
import Combine
import Axyle

struct SessionAnalyticsDashboard: View {
    @State private var allEvents: [AnalyticsEvent] = []
    @State private var selectedEventType: String = "All Events"
    @State private var filteredEvents: [AnalyticsEvent] = []

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                sessionOverviewCard
                eventsByTypeCard
                // eventsByScreenCard
                // eventFilterSection
                Button(action: refreshStats) {
                    Label("Refresh Stats", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .onReceive(timer) { _ in
            refreshStats()
        }
        .onAppear {
            refreshStats()
        }
    }

    private var sessionOverviewCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Overview")
                .font(.headline)
            if let stats = Axyle.shared.getSessionStats() {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Events")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(stats.totalEvents)")
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Duration")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(formatDuration(stats.sessionDuration))
                            .font(.title2)
                            .fontWeight(.semibold)
                    }
                }
                .padding()
            } else {
                Text("No session data")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }

    private var eventsByTypeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Events by Type")
                .font(.headline)
            if let stats = Axyle.shared.getSessionStats(), !stats.eventsByType.isEmpty {
                ForEach(Array(stats.eventsByType.keys.sorted()), id: \.self) { typeName in
                    HStack {
                        Text(typeName)
                            .font(.subheadline)
                        Spacer()
                        Text("\(stats.eventsByType[typeName] ?? 0)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .padding(.vertical, 4)
                }
                .padding(.horizontal)
            } else {
                Text("No events yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }

    private func refreshStats() {
        allEvents = Axyle.shared.getSessionEvents()
        if selectedEventType == "All Events" {
            filteredEvents = allEvents
        } else {
            filteredEvents = allEvents.filter { $0.name == selectedEventType }
        }
    }

    private func formatDuration(_ ms: Int64) -> String {
        let seconds = Int(ms) / 1000
        let mins = seconds / 60
        let secs = seconds % 60
        if mins > 0 {
            return "\(mins)m \(secs)s"
        }
        return "\(secs)s"
    }
}
