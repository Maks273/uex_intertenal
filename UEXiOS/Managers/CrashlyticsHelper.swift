//
//  CrashlyticsHelper.swift
//  UEXiOS
//

import Foundation

enum CrashlyticsHelper {
    static func triggerTestCrash() {
        #if DEBUG
        fatalError("Crashlytics test crash")
        #endif
    }
}
