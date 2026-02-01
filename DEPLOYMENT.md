# Deployment Guide

This guide will help you publish the Axyle SDK to GitHub and make it available for installation via Swift Package Manager.

## Prerequisites

- Git installed on your machine
- GitHub account with repository created at: https://github.com/khushxxl/axyle-ios-sdk

## Step 1: Initialize Git Repository (If Not Already Done)

```bash
cd /Users/khushaalchoithramani/Desktop/test-app/swift-sdk
git init
git remote add origin https://github.com/khushxxl/axyle-ios-sdk.git
```

## Step 2: Add All Files

```bash
git add .
```

## Step 3: Create Initial Commit

```bash
git commit -m "Initial release of Axyle SDK v1.0.0"
```

## Step 4: Push to GitHub

```bash
git branch -M main
git push -u origin main
```

## Step 5: Create Version Tag

For Swift Package Manager to work properly, you need to create version tags:

```bash
# Create version tag
git tag 1.0.0

# Push tag to GitHub
git push origin 1.0.0
```

## Step 6: Verify Installation

Test that the SDK can be installed:

1. Create a new Xcode project
2. Go to **File → Add Packages...**
3. Enter: `https://github.com/khushxxl/axyle-ios-sdk`
4. Select version: "Up to Next Major Version: 1.0.0"
5. Click "Add Package"
6. Verify it installs successfully

## Future Releases

When releasing a new version:

```bash
# Make your changes
git add .
git commit -m "Release v1.1.0"

# Create and push tag
git tag 1.1.0
git push origin main
git push origin 1.1.0
```

## Versioning Guidelines

Follow [Semantic Versioning](https://semver.org/):
- **MAJOR** (1.0.0): Breaking changes
- **MINOR** (1.1.0): New features, backward compatible
- **PATCH** (1.0.1): Bug fixes, backward compatible

## GitHub Releases

You can also create GitHub releases for better visibility:

1. Go to: https://github.com/khushxxl/axyle-ios-sdk/releases
2. Click "Create a new release"
3. Choose tag: `1.0.0`
4. Add release notes
5. Publish release

## Installation URL for Users

Users can install your SDK using:

**Xcode:**
- File → Add Packages...
- URL: `https://github.com/khushxxl/axyle-ios-sdk`

**Package.swift:**
```swift
dependencies: [
    .package(url: "https://github.com/khushxxl/axyle-ios-sdk", from: "1.0.0")
]
```

