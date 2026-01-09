# Xcode Project Setup Guide

## Quick Start (5 minutes)

### Step 1: Create New Xcode Project

1. Open **Xcode**
2. **File** → **New** → **Project** (or `Cmd+Shift+N`)
3. Select **iOS** → **App**
4. Click **Next**
5. Fill in:
   - **Product Name**: `SwiftAnalyticsTestApp`
   - **Team**: (Your team or None)
   - **Organization Identifier**: `com.yourcompany` (or any identifier)
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: None
   - **Minimum iOS**: **13.0**
6. Click **Next**
7. Choose a location and click **Create**

### Step 2: Add SwiftAnalytics Package

1. In Xcode, select your **project** (top item in navigator)
2. Select your **app target** (SwiftAnalyticsTestApp)
3. Click **Package Dependencies** tab
4. Click the **+** button (bottom left)
5. Click **Add Local...**
6. Navigate to: `/Users/khushaalchoithramani/Desktop/test-app/swift-sdk`
7. Click **Add Package**
8. Make sure **SwiftAnalytics** library is checked
9. Click **Add Package**

### Step 3: Add Test App Files

1. In Xcode, **right-click** on your project folder in the navigator
2. Select **Add Files to "SwiftAnalyticsTestApp"...**
3. Navigate to: `/Users/khushaalchoithramani/Desktop/test-app/swift-sdk/TestApp`
4. Select these files:
   - `App.swift`
   - `ContentView.swift`
   - `AnalyticsViewModel.swift`
   - `HomeScreen.swift`
   - `ProfileScreen.swift`
5. Make sure:
   - ✅ **Copy items if needed** is checked
   - ✅ Your app target is selected
6. Click **Add**

### Step 4: Replace Default Files

1. **Delete** the default `ContentView.swift` that Xcode created (if it exists)
2. **Delete** the default `App.swift` that Xcode created (if it exists)
3. The files you just added will be used instead

### Step 5: Update API Key

1. Open `App.swift` in Xcode
2. Find this line:
   ```swift
   apiKey: "test-api-key-123",
   ```
3. Replace `"test-api-key-123"` with your actual API key (or leave it for testing)

### Step 6: Build and Run

1. Select a **simulator** (e.g., iPhone 15 Pro)
2. Press **Cmd+R** or click the **Play** button (▶️)
3. Wait for the app to build and launch
4. You should see the test app interface!

## Troubleshooting

### "No such module 'SwiftAnalytics'"

- Make sure you added the package correctly
- Try: **File** → **Packages** → **Reset Package Caches**
- Clean build: **Product** → **Clean Build Folder** (`Shift+Cmd+K`)

### Build Errors

- Make sure all test app files are added to your target
- Check that SwiftAnalytics appears in **Package Dependencies**
- Try restarting Xcode

### App Crashes on Launch

- Check the console for error messages
- Make sure the API key is set (even if it's a test key)
- Verify all files are properly added to the target

## What to Test

Once the app is running:

1. ✅ **SDK Status** - Should show "SDK Initialized" (green dot)
2. ✅ **Track Events** - Tap buttons to track different events
3. ✅ **Screen Tracking** - Navigate to Home/Profile screens
4. ✅ **Queue Size** - Watch it increase as you track events
5. ✅ **Event Log** - See all tracked events in real-time
6. ✅ **Flush Events** - Manually send events to API
7. ✅ **User Management** - Test identify/reset
8. ✅ **Privacy** - Test opt-out/opt-in

## Next Steps

- Check Xcode console for SDK debug logs
- Monitor network requests (if you have a backend)
- Test offline functionality (airplane mode)
- Test session timeout (wait 30+ minutes)

Enjoy testing! 🚀
