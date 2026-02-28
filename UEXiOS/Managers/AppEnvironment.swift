//
//  AppEnvironment.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation

enum BundleID {
    static var current: String {
        Bundle.main.bundleIdentifier ?? "com.quanta.tech.systems.llc.uexfinance"
    }
}

enum AppEnvironment {
    case DEBUG
    case APPSTORE
}

struct Constants {
    static var environment: AppEnvironment {
        #if DEBUG
        return .DEBUG
        #else
        return .DEBUG // TODO: change later
        #endif
    }
}

/// Single source for API and web base URLs. Use instead of duplicating environment checks.
enum EnvironmentConfig {
    static var apiBaseURL: String {
        Constants.environment == .DEBUG ? "https://api.stage-copr-qtech.site" : "https://api.uex.us"
    }
    static var apiBaseURLWithPath: String {
        apiBaseURL + "/api/"
    }
    static var webBaseURL: String {
        Constants.environment == .DEBUG ? "https://stage-copr-qtech.site" : "https://uex.us"
    }
    static var webBaseURLWithPath: String {
        webBaseURL + "/api/"
    }
}
