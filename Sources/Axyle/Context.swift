//
//  Context.swift
//  Axyle
//
//  Context collector for device and app information
//

import Foundation
#if os(iOS) || os(tvOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

class ContextCollector {
    static func getContext(environment: String) -> EventContext {
        let app = getAppInfo()
        let device = getDeviceInfo()
        let os = getOSInfo()
        let screen = getScreenInfo()
        let locale = getLocale()
        let timezone = getTimezone()
        
        return EventContext(
            app: app,
            device: device,
            os: os,
            screen: screen,
            locale: locale,
            timezone: timezone,
            environment: environment
        )
    }
    
    private static func getAppInfo() -> AppInfo {
        let bundle = Bundle.main
        let name = bundle.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Unknown"
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        let namespace = bundle.bundleIdentifier ?? "unknown"
        
        return AppInfo(name: name, version: version, build: build, namespace: namespace)
    }
    
    private static func getDeviceInfo() -> DeviceInfo {
        #if os(iOS)
        let device = UIDevice.current
        let model = device.model
        let name = device.name
        let systemName = device.systemName
        let deviceId = UIDevice.current.identifierForVendor?.uuidString
        
        // Determine device type
        let deviceType: String
        switch UIDevice.current.userInterfaceIdiom {
        case .phone:
            deviceType = "PHONE"
        case .pad:
            deviceType = "TABLET"
        case .tv:
            deviceType = "TV"
        default:
            deviceType = "UNKNOWN"
        }
        
        return DeviceInfo(
            id: deviceId,
            manufacturer: "Apple",
            model: model,
            name: name,
            type: deviceType,
            brand: "Apple"
        )
        #elseif os(macOS)
        let deviceType = "DESKTOP"
        let host = Host.current()
        let name = host.localizedName ?? "Mac"
        
        return DeviceInfo(
            id: nil,
            manufacturer: "Apple",
            model: "Mac",
            name: name,
            type: deviceType,
            brand: "Apple"
        )
        #else
        return DeviceInfo(
            id: nil,
            manufacturer: "Apple",
            model: "Unknown",
            name: "Unknown",
            type: "UNKNOWN",
            brand: "Apple"
        )
        #endif
    }
    
    private static func getOSInfo() -> OSInfo {
        #if os(iOS)
        let device = UIDevice.current
        return OSInfo(name: device.systemName, version: device.systemVersion)
        #elseif os(macOS)
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let versionString = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        return OSInfo(name: "macOS", version: versionString)
        #else
        return OSInfo(name: "Unknown", version: "1.0")
        #endif
    }
    
    private static func getScreenInfo() -> ScreenInfo {
        #if os(iOS) || os(tvOS)
        let screen = UIScreen.main
        let bounds = screen.bounds
        let scale = screen.scale
        return ScreenInfo(
            width: Int(bounds.width),
            height: Int(bounds.height),
            density: Double(scale)
        )
        #elseif os(macOS)
        if let screen = NSScreen.main {
            let frame = screen.frame
            return ScreenInfo(
                width: Int(frame.width),
                height: Int(frame.height),
                density: 1.0
            )
        }
        return ScreenInfo(width: 1920, height: 1080, density: 1.0)
        #else
        return ScreenInfo(width: 0, height: 0, density: 1.0)
        #endif
    }
    
    private static func getLocale() -> String {
        return Locale.current.identifier
    }
    
    private static func getTimezone() -> String {
        return TimeZone.current.identifier
    }
}

