//
//  AppEnvironment.swift
//  UEXiOS
//
//  Created by Maks Paidych on 27.11.2025.
//


enum AppEnvironment {
    case DEBUG
    case APPSTORE
}

struct Constants {
    
    static var environment: AppEnvironment {
        #if DEBUG
        return .APPSTORE
        #else
        return .APPSTORE
        #endif
    }
    
}
