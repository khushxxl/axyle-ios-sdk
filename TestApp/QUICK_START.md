# Quick Start - Open in Xcode

## Method 1: Create New Project (Recommended - 5 minutes)

### Step 1: Create Project

1. Open **Xcode**
2. Press `Cmd+Shift+N` (or File → New → Project)
3. Select **iOS** → **App** → **Next**
4. Fill in:
   - **Product Name**: `SwiftAnalyticsTestApp`
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Minimum iOS**: **13.0**
5. Click **Next** → Choose location → **Create**

### Step 2: Add SwiftAnalytics Package

1. In Xcode, click your **project name** (top of left sidebar)
2. Select your **app target** (SwiftAnalyticsTestApp)
3. Click **Package Dependencies** tab
4. Click **+** button
5. Click **Add Local...**
6. Navigate to: `/Users/khushaalchoithramani/Desktop/test-app/swift-sdk`
7. Click **Add Package** → **Add Package**

### Step 3: Add Test Files

1. In Xcode, **right-click** your project folder
2. Select **Add Files to "SwiftAnalyticsTestApp"...**
3. Navigate to: `/Users/khushaalchoithramani/Desktop/test-app/swift-sdk/TestApp`
4. Select **ALL** `.swift` files:
   - `App.swift`
   - `ContentView.swift`
   - `AnalyticsViewModel.swift`
   - `HomeScreen.swift`
   - `ProfileScreen.swift`
5. Check ✅ **Copy items if needed**
6. Check ✅ Your app target
7. Click **Add**

### Step 4: Delete Default Files

1. Find and **delete** the default `ContentView.swift` Xcode created
2. Find and **delete** the default `App.swift` Xcode created
3. (The files you just added will replace them)

### Step 5: Run!

1. Select a simulator (iPhone 15 Pro)
2. Press `Cmd+R`
3. App should launch! 🎉

---

## Method 2: Open Existing Project (If you already created one)

If you already have an Xcode project:

1. Open your `.xcodeproj` file in Xcode
2. Follow **Step 2** and **Step 3** above to add the package and files
3. Make sure to replace any existing `App.swift` and `ContentView.swift`

---

## Troubleshooting

### "No such module 'SwiftAnalytics'"

**Fix**:

- Make sure you added the package from the correct directory
- Try: **File** → **Packages** → **Reset Package Caches**
- Clean build: `Shift+Cmd+K`

### Build Errors

**Fix**:

- Make sure all `.swift` files are added to your target
- Check **Target Membership** for each file (right-click file → Target Membership)

### Can't find the package directory

**Fix**:

- The path should be: `/Users/khushaalchoithramani/Desktop/test-app/swift-sdk`
- Make sure the `Package.swift` file exists in that directory

---

## Visual Guide

```
Xcode Project Structure:
├── SwiftAnalyticsTestApp (Project)
│   ├── SwiftAnalyticsTestApp (Target)
│   │   ├── App.swift ✅ (from TestApp/)
│   │   ├── ContentView.swift ✅ (from TestApp/)
│   │   ├── AnalyticsViewModel.swift ✅ (from TestApp/)
│   │   ├── HomeScreen.swift ✅ (from TestApp/)
│   │   └── ProfileScreen.swift ✅ (from TestApp/)
│   └── Package Dependencies
│       └── SwiftAnalytics ✅ (local package)
```

---

## Need Help?

If you're stuck:

1. Make sure Xcode is up to date (Xcode 14+)
2. Try creating a fresh project
3. Check the console for specific error messages
4. Verify the SDK package path is correct
