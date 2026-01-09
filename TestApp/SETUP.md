# Quick Setup Guide

## Step-by-Step Xcode Setup

### 1. Create New Project

```
1. Open Xcode
2. File → New → Project
3. iOS → App
4. Product Name: SwiftAnalyticsTestApp
5. Interface: SwiftUI
6. Language: Swift
7. Minimum iOS: 13.0
8. Save the project
```

### 2. Add SwiftAnalytics Package

```
1. In Xcode, select your project in the navigator
2. Select your app target
3. Go to "Package Dependencies" tab
4. Click the "+" button
5. Click "Add Local..."
6. Navigate to: /Users/khushaalchoithramani/Desktop/test-app/swift-sdk
7. Click "Add Package"
8. Make sure "SwiftAnalytics" is checked
9. Click "Add Package"
```

### 3. Add Test App Files

```
1. In Xcode, right-click on your project
2. Select "Add Files to [ProjectName]..."
3. Navigate to: /Users/khushaalchoithramani/Desktop/test-app/swift-sdk/TestApp
4. Select all .swift files (App.swift, ContentView.swift, etc.)
5. Make sure "Copy items if needed" is checked
6. Make sure your app target is selected
7. Click "Add"
```

### 4. Update API Key

```
1. Open App.swift in Xcode
2. Find the line: apiKey: "test-api-key-123"
3. Replace with your actual API key
```

### 5. Build and Run

```
1. Select a simulator (e.g., iPhone 15)
2. Press Cmd+R or click the Play button
3. The app should launch and you can start testing!
```

## Troubleshooting

### Package Not Found
- Make sure you're adding the package from the correct directory
- The directory should contain `Package.swift`

### Build Errors
- Make sure all test app files are added to your target
- Check that SwiftAnalytics package is linked to your target
- Clean build folder: Product → Clean Build Folder (Shift+Cmd+K)

### SDK Not Initializing
- Check console logs for errors
- Verify API key is set correctly
- Make sure network permissions are granted (if needed)

## Testing Checklist

- [ ] App launches without errors
- [ ] SDK status shows "SDK Initialized"
- [ ] Can track simple events
- [ ] Can track events with properties
- [ ] Screen tracking works when navigating
- [ ] Queue size updates when tracking events
- [ ] Can flush events manually
- [ ] Event log shows tracked events
- [ ] User identification works
- [ ] Opt-out/opt-in works

