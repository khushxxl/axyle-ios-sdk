# SwiftAnalytics Test App

A simple iOS test application to test the SwiftAnalytics SDK.

## Setup Instructions

### Option 1: Create New Xcode Project (Recommended)

1. Open Xcode
2. Create a new project:
   - File → New → Project
   - Choose "iOS" → "App"
   - Product Name: `SwiftAnalyticsTestApp`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum iOS: 13.0

3. Add the SwiftAnalytics SDK as a local package:
   - In Xcode, go to File → Add Packages...
   - Click "Add Local..."
   - Navigate to the `swift-sdk` folder (parent directory)
   - Select the folder containing `Package.swift`
   - Click "Add Package"

4. Copy the test app files:
   - Copy all files from `TestApp/` folder to your Xcode project
   - Replace the default `App.swift` and `ContentView.swift` with the ones from TestApp

5. Update the API key:
   - Open `App.swift`
   - Replace `"test-api-key-123"` with your actual API key

6. Build and run:
   - Select a simulator or device
   - Press Cmd+R to build and run

### Option 2: Use Existing Project

1. Open your existing Xcode project
2. Add the SwiftAnalytics SDK as a local package (see Option 1, step 3)
3. Copy the test app files to your project
4. Make sure your app target includes the SwiftAnalytics package

## Features

The test app includes:

- **Event Tracking**: Test simple events, events with properties, and purchase events
- **Screen Tracking**: Navigate between screens to test automatic screen tracking
- **User Management**: Identify users, reset user data
- **Privacy Controls**: Opt-out/in, delete user data
- **Queue Management**: View queue size and manually flush events
- **Event Log**: View a log of all tracked events in real-time

## Testing

1. **Initialize SDK**: The SDK initializes automatically when the app launches
2. **Track Events**: Tap buttons to track different types of events
3. **Navigate Screens**: Use navigation links to test screen tracking
4. **Monitor Queue**: Watch the queue size increase as you track events
5. **Flush Events**: Manually flush events to send them to the API
6. **Check Logs**: View the event log to see all tracked events

## Debug Mode

The app is configured with `debug: true` by default, so you'll see console logs from the SDK. Check Xcode's console for detailed logging.

## Notes

- Make sure to update the API key in `App.swift` before running
- The SDK will queue events locally if the API key is invalid or network is unavailable
- Events are automatically flushed every 10 seconds (configurable)
- Session timeout is set to 30 minutes by default

