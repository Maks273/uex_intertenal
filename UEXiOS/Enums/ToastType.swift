//
//  ToastType.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.02.2026.
//

import SwiftUI

enum ToastType {
    case success, warning, error, info
    
    var icon: String {
        switch self {
        case .success: return "circle_check_fill_ic"
        case .warning: return "circle_alert_fill_ic"
        case .error: return "circle_x_fill_ic"
        case .info: return "info_fill_ic"
        }
    }
    
    var color: Color {
        switch self {
        case .success: return .green
        case .warning: return .yellow
        case .error: return .red
        case .info: return .blue
        }
    }
    
    var style: AnyShapeStyle {
        switch self {
        case .success:
            return AnyShapeStyle(
                LinearGradient(
                    stops: [
                        .init(color: Color(red: 0, green: 1, blue: 0.68), location: 0),
                        .init(color: Color(red: 0, green: 0.4, blue: 0.87), location: 1),
                    ],
                    startPoint: UnitPoint(x: 0, y: 0.5),
                    endPoint: UnitPoint(x: 1, y: 0.5)
                )
            )

        case .warning:
            return AnyShapeStyle(
                Color.yellow.opacity(0.3)
            )

        case .error:
            return AnyShapeStyle(
                Color.primaryDarkRed.opacity(0.2)
            )

        case .info:
            return AnyShapeStyle(
                Color.primaryBlue
            )
        }
    }
    
    var borderColor: Color {
        return .white.opacity(0.1)
    }
}


enum ToastHaptic {
    static func trigger(for type: ToastType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        
        switch type {
        case .success:
            generator.notificationOccurred(.success)
        case .warning:
            generator.notificationOccurred(.warning)
        case .error:
            generator.notificationOccurred(.error)
        case .info:
            generator.notificationOccurred(.success)
        }
    }
}
