//
//  String+Extension.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation

extension String {
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    /// Formats a decimal string while preserving precision and removing trailing zeros.
    func formattedDecimal() -> String {
        let sanitized = self
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) else {
            return self
        }
        
        let precision: Int
        if let dotIndex = sanitized.firstIndex(of: ".") {
            let fractional = sanitized[sanitized.index(after: dotIndex)...]
            let trimmedFractional = fractional.reversed().drop(while: { $0 == "0" })
            precision = trimmedFractional.count
        } else {
            precision = 0
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = self.contains(",")
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = max(0, precision)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: decimal as NSDecimalNumber) ?? self
    }

    /// Formats a decimal string to a fixed precision.
    func formattedDecimal(precision: Int, usesGroupingSeparator: Bool = false) -> String {
        let clampedPrecision = max(0, precision)
        let sanitized = self
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) else {
            return self
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = usesGroupingSeparator
        formatter.minimumFractionDigits = clampedPrecision
        formatter.maximumFractionDigits = clampedPrecision
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: decimal as NSDecimalNumber) ?? self
    }
    
    /// Converts UTC date string to local timezone and formats it
    /// Input format: "yyyy-MM-dd HH:mm:ss" (UTC)
    /// Output format: "dd.MM.yyyy, HH:mm:ss" (Local timezone)
    func formattedDateFromUTC() -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        inputFormatter.timeZone = TimeZone(identifier: "UTC")
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        guard let date = inputFormatter.date(from: self) else {
            return self
        }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "MM/dd/yyyy hh:mm a"
        outputFormatter.timeZone = .current
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")

        return outputFormatter.string(from: date)
    }
}

