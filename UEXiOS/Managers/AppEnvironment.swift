//
//  AppEnvironment.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//

import Foundation

enum BundleID {
    static var current: String {
        Bundle.main.bundleIdentifier ?? "com.quanta.tech.systems.llc.uex.app"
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
        return .APPSTORE
        #endif
    }
}
