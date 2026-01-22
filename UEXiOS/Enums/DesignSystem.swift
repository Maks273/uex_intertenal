//
//  DesignSystem.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

enum DesignSystem {
    enum Spacing {
        static let xxs: CGFloat = 5
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let sm: CGFloat = 10
        static let m: CGFloat = 12
        static let lg: CGFloat = 15
        static let l: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 23
    }
    
    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 10
        static let l: CGFloat = 12
        static let xl: CGFloat = 15
        static let pill: CGFloat = 35
    }
    
    enum Border {
        static let thin: CGFloat = 1
    }
    
    enum Opacity {
        static let subtle: Double = 0.08
        static let soft: Double = 0.1
        static let medium: Double = 0.12
    }
}

