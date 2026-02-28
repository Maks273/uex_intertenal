//
//  String+Extension.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import Foundation

enum DecimalFormatStyle {
    case trimZeros        // 78,875.0000000 → 78,875
    case fixed            // 100 → 100.00
}

extension String {
    /// Trims only leading whitespace/newlines (keeps trailing while typing).
    func trimmingLeadingWhitespaceAndNewlines() -> String {
        // `isWhitespace` includes spaces, tabs, and newlines.
        guard let idx = firstIndex(where: { !$0.isWhitespace }) else { return "" }
        return String(self[idx...])
    }
    
    /// Ensures the first non-whitespace character is uppercased.
    /// Example: "maks" -> "Maks", " o'neill" -> "O'neill"
    func ensuringLeadingCapitalLetter() -> String {
        let trimmedLeading = trimmingLeadingWhitespaceAndNewlines()
        guard let first = trimmedLeading.first else { return trimmedLeading }
        let upperFirst = String(first).uppercased()
        // Avoid work if already uppercased.
        guard upperFirst != String(first) else { return trimmedLeading }
        return upperFirst + trimmedLeading.dropFirst()
    }
    
    /// True if the first non-whitespace character is an uppercase letter.
    var startsWithCapitalLetter: Bool {
        let trimmedLeading = trimmingLeadingWhitespaceAndNewlines()
        guard let first = trimmedLeading.first else { return false }
        let s = String(first)
        // Require a letter and it must be uppercase.
        return s.rangeOfCharacter(from: .letters) != nil && s == s.uppercased()
    }
    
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
    func formattedDecimal(
        precision: Int,
        usesGroupingSeparator: Bool = true,
        style: DecimalFormatStyle = .trimZeros
    ) -> String {

        let sanitized = self
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")

        guard let decimal = Decimal(string: sanitized,
                                    locale: Locale(identifier: "en_US_POSIX")) else {
            return self
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = usesGroupingSeparator
        formatter.locale = Locale(identifier: "en_US_POSIX")

        switch style {
        case .trimZeros:
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = max(0, precision)

        case .fixed:
            formatter.minimumFractionDigits = max(0, precision)
            formatter.maximumFractionDigits = max(0, precision)
        }

        return formatter.string(from: decimal as NSDecimalNumber) ?? self
    }

    /// Formats a decimal string by keeping the first contiguous non-zero run in the fractional part.
    /// Example: 2.01000100 -> 2.01, 2.00000010 -> 2.0000001
    func formattedDecimalCompact(usesGroupingSeparator: Bool = false) -> String {
        let sanitized = self
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard !sanitized.isEmpty else { return self }

        let sign: String
        let numeric: String
        if sanitized.hasPrefix("-") {
            sign = "-"
            numeric = String(sanitized.dropFirst())
        } else if sanitized.hasPrefix("+") {
            sign = "+"
            numeric = String(sanitized.dropFirst())
        } else {
            sign = ""
            numeric = sanitized
        }

        let parts = numeric.split(separator: ".", omittingEmptySubsequences: false)
        let integerPart = parts.first.map(String.init) ?? "0"
        let fractionalPart = parts.count > 1 ? String(parts[1]) : ""

        let formattedInteger: String
        if usesGroupingSeparator, let integerDecimal = Decimal(string: integerPart, locale: Locale(identifier: "en_US_POSIX")) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = true
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formattedInteger = formatter.string(from: integerDecimal as NSDecimalNumber) ?? integerPart
        } else {
            formattedInteger = integerPart
        }

        guard !fractionalPart.isEmpty else { return sign + formattedInteger }
        guard fractionalPart.contains(where: { $0 != "0" }) else { return sign + formattedInteger }

        let characters = Array(fractionalPart)
        var firstNonZeroIndex: Int?
        for (index, char) in characters.enumerated() {
            if char != "0" {
                firstNonZeroIndex = index
                break
            }
        }
        guard let startIndex = firstNonZeroIndex else { return sign + formattedInteger }

        var endIndex = startIndex
        var index = startIndex + 1
        while index < characters.count {
            if characters[index] == "0" {
                break
            }
            endIndex = index
            index += 1
        }

        let trimmedFraction = String(characters[0...endIndex])
        return sign + formattedInteger + "." + trimmedFraction
    }
    
    /// Converts UTC date string to local timezone and formats it
    /// Input format: "yyyy-MM-dd HH:mm:ss" (UTC)
    /// Output format: "dd.MM.yyyy, HH:mm:ss" (Local timezone)
    func formattedDateFromUTC(dateFormat: String = "yyyy-MM-dd HH:mm:ss") -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = dateFormat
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

