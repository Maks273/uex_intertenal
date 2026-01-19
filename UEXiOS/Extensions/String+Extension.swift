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
    
    /// Formats a decimal string by removing decimal point and zeros only when ALL fractional digits are zeros
    func formattedDecimal() -> String {
        // Check if string contains a decimal point
        guard self.contains(".") else {
            return self
        }
        
        // Split into integer and fractional parts
        let parts = self.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            return self
        }
        
        let integerPart = String(parts[0])
        let fractionalPart = String(parts[1])
        
        // Only remove decimal point and zeros if ALL fractional digits are zeros
        if fractionalPart.trimmingCharacters(in: CharacterSet(charactersIn: "0")).isEmpty && !fractionalPart.isEmpty {
            // All digits after decimal are zeros, return just the integer part
            return integerPart.isEmpty ? "0" : integerPart
        }
        
        // Otherwise, return the original string unchanged
        return self
    }

    /// Formats a decimal string to a fixed precision.
    func formattedDecimal(precision: Int, usesGroupingSeparator: Bool = false) -> String {
        let clampedPrecision = max(0, precision)
        let sanitized = self.replacingOccurrences(of: ",", with: "")
        guard let decimal = Decimal(string: sanitized, locale: Locale(identifier: "en_US_POSIX")) else {
            return self
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = usesGroupingSeparator
        formatter.minimumFractionDigits = clampedPrecision
        formatter.maximumFractionDigits = clampedPrecision
        formatter.locale = .current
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

