//
//  PhoneFieldView.swift
//  UEXiOS
//
//  Reusable phone number field using iPhoneNumberField library (flag, format, E.164).
//

import SwiftUI
import UIKit
import iPhoneNumberField
internal import PhoneNumberKit

struct PhoneFieldView: View {
    private static let phoneNumberKit = PhoneNumberKit()

    /// Список країн для пікера (sign-up без API). Тільки ISO 2-літерні коди (без 001, +800 тощо), щоб усі мали прапор.
    static let defaultCountriesForPicker: [CountryResponse] = {
        let kit = PhoneNumberKit()
        var list: [CountryResponse] = []
        for code in 1...999 {
            guard let regions = kit.countries(withCode: UInt64(code)) else { continue }
            for (idx, region) in regions.enumerated() where region.count == 2 {
                list.append(CountryResponse(id: code * 1000 + idx, shortName: region, name: nil, phoneCode: code))
            }
        }
        return list.sorted { ($0.shortName ?? "") < ($1.shortName ?? "") }
    }()

    private static func regionAndCodeFromPrefix(_ rawText: String) -> (region: String, code: Int)? {
        let s = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard s.hasPrefix("+") else { return nil }
        let afterPlus = s.dropFirst().prefix(while: { $0.isNumber })
        guard let code = Int(String(afterPlus)), code > 0 else { return nil }
        guard let region = phoneNumberKit.countries(withCode: UInt64(code))?.first else { return nil }
        return (region, code)
    }

    @Binding var phoneNumber: String
    @Binding var showError: Bool
    @FocusState.Binding var isFocused: Bool
    /// Optional: default region (e.g. "US"). Lib has its own country list; this is only when we have it (e.g. after loadCountries).
    @Binding var selectedCountry: CountryResponse?
    var onSelectCountry: () -> Void
    /// Called when a valid number is parsed; passes E.164 (e.g. "+12015550123") or "" when invalid/empty. Use for validation and API.
    var onE164Change: ((String) -> Void)? = nil
    /// Inactive hint (e.g. "Phone *"); shown in floating label when field is empty.
    var inactivePlaceholder: String = "Phone"
    /// Pass nil so the library shows country code in the field; we show our placeholder in the floating label.
    var isMandatory: Bool = true

    /// Library expects Binding<Bool>; we keep it in sync with parent's isFocused.
    @State private var isPhoneEditing: Bool = false
    /// Region chosen by user in the library's picker or from typed number; prevents reverting to default.
    @State private var syncedRegion: String?

    private var borderColor: Color {
        if showError {
            return .primaryRed
        } else if isFocused || isPhoneEditing {
            return Color.primaryGreenBorder
        } else {
            return Color.white.opacity(0.1)
        }
    }

    private var isActive: Bool {
        isFocused || !phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            inputContainer
                .onAppear {
                    print("[PhoneField] 📍 view appeared")
                    if phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        let code = selectedCountry?.phoneCode ?? 1
                        phoneNumber = "+\(code) "
                        if syncedRegion == nil {
                            syncedRegion = selectedCountry?.shortName ?? "US"
                        }
                        print("[PhoneField] onAppear: applied default → phoneNumber=\(phoneNumber), syncedRegion=\(syncedRegion ?? "nil"), selectedCountry=\(selectedCountry?.shortName ?? "nil")")
                    } else {
                        print("[PhoneField] onAppear: already has text → phoneNumber=\(phoneNumber), syncedRegion=\(syncedRegion ?? "nil"), selectedCountry=\(selectedCountry?.shortName ?? "nil")")
                    }
                }
                .onChange(of: selectedCountry) { _, newCountry in
                    print("[PhoneField] 📍 onChange(selectedCountry) [parent/custom picker set] new=\(newCountry?.shortName ?? "nil") code=\(newCountry?.phoneCode ?? -1)")
                    guard let code = newCountry?.phoneCode else { print("[PhoneField] selectedCountry has no phoneCode, skip"); return }
                    let prefix = "+\(code) "
                    phoneNumber = prefix
                    syncedRegion = newCountry?.shortName
                    print("[PhoneField] → set phoneNumber=\(prefix), syncedRegion=\(syncedRegion ?? "nil")")
                }
                .onChange(of: phoneNumber) { _, newText in
                    guard let pair = Self.regionAndCodeFromPrefix(newText) else { return }
                    if syncedRegion != pair.region {
                        print("[PhoneField] 📍 onChange(phoneNumber) → syncing from prefix '\(newText)' region=\(pair.region) +\(pair.code)")
                        syncedRegion = pair.region
                        selectedCountry = CountryResponse(id: 0, shortName: pair.region, phoneCode: pair.code)
                    }
                }
            if showError {
                Text(phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Phone is required" : "Please enter a valid phone number")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryRed)
                    .padding(.leading, 20)
            }
        }
    }

    /// Floating label: "Phone *" when empty, "201-555-0123" when focused/typing; country code stays visible in the field (placeholder: nil).
    private var phoneLabel: some View {
        HStack(spacing: 0) {
            Text(inactivePlaceholder)
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.tertiaryText)
            if isMandatory {
                Text(" *")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryGreen)
            }
        }
    }

    private var phoneField: some View {
        let editingBinding = Binding(
            get: { isPhoneEditing },
            set: { new in
                print("[PhoneField] 📍 user/focus: isEditing=\(new) (field \(new ? "focused" : "lost focus"))")
                isPhoneEditing = new
                isFocused = new
            }
        )
        let region = syncedRegion ?? selectedCountry?.shortName ?? "US"
        print("[PhoneField] phoneField build: syncedRegion=\(syncedRegion ?? "nil"), selectedCountry=\(selectedCountry?.shortName ?? "nil") → region=\(region)")
        let isFocusedBinding = Binding(
            get: { isFocused },
            set: { isFocused = $0 }
        )
        return PhoneNumberFieldInner(
            placeholder: nil,
            text: $phoneNumber,
            isEditing: editingBinding,
            region: region,
            showError: $showError,
            onE164Change: onE164Change,
            onRegionChange: { newRegion, phoneCode in
                print("[PhoneField] 📍 onRegionChange [from library picker or typed prefix] region=\(newRegion) +\(phoneCode)")
                syncedRegion = newRegion
                selectedCountry = CountryResponse(id: 0, shortName: newRegion, phoneCode: phoneCode)
                let newPrefix = "+\(phoneCode) "
                if !phoneNumber.hasPrefix(newPrefix) {
                    phoneNumber = newPrefix
                }
                print("[PhoneField] → syncedRegion=\(newRegion), selectedCountry=\(selectedCountry?.shortName ?? "nil"), phoneNumber=\(phoneNumber)")
            },
            isFocused: isFocusedBinding,
            isPhoneEditing: $isPhoneEditing,
            onSelectCountry: onSelectCountry
        )
    }

    private var inputContainer: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Add the floating label at the top when active
            if isActive {
                phoneLabel
                    .padding(.bottom, 2)
            }
            
            phoneField
                .overlay(alignment: .leading) {
                    // Tappable area over flag + country code to open custom country picker (library picker disabled via flagSelectable(false)).
                    Color.clear
                        .frame(width: 80)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelectCountry() }
                }
                .overlay(alignment: .leading) {
                    // Only show placeholder when inactive and empty
                    if !isActive && phoneNumber.isEmpty {
                        HStack(spacing: 0) {
                            Text(inactivePlaceholder)
                                .customFont(font: .robotoRegular, size: .headline)
                                .foregroundStyle(.tertiaryText)
                            if isMandatory {
                                Text(" *")
                                    .customFont(font: .robotoRegular, size: .headline)
                                    .foregroundStyle(.primaryGreen)
                            }
                        }
                        .padding(.leading, 44)
                        .allowsHitTesting(false)
                    }
                }
        }
        .padding(.vertical, isActive ? 9 : 20)
        .padding(.horizontal, 20)
        .background(.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}

// MARK: - Inner view to avoid compiler type-check limit on long modifier chain
private struct PhoneNumberFieldInner: View {
    let placeholder: String?
    @Binding var text: String
    @Binding var isEditing: Bool
    let region: String
    @Binding var showError: Bool
    var onE164Change: ((String) -> Void)?
    /// Called when region is known (valid number or prefix from library picker). Passes (regionCode, phoneCode) so parent can sync selectedCountry.
    var onRegionChange: ((String, Int) -> Void)?
    @Binding var isFocused: Bool
    @Binding var isPhoneEditing: Bool
    var onSelectCountry: () -> Void

    private static let phoneNumberKit = PhoneNumberKit()

    /// Визначає (регіон, код) за префіксом у полі ("+44 ", "+1") щоб обрана країна не скидалась і selectedCountry оновлювався.
    private static func regionAndCodeFromPrefix(_ rawText: String) -> (region: String, code: Int)? {
        let s = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard s.hasPrefix("+") else { print("[PhoneField] regionFromPrefix: no '+' in '\(s)'"); return nil }
        let afterPlus = s.dropFirst().prefix(while: { $0.isNumber })
        guard let code = Int(String(afterPlus)), code > 0 else {
            print("[PhoneField] regionFromPrefix: invalid code from '\(s)' → digits='\(afterPlus)'")
            return nil
        }
        guard let region = phoneNumberKit.countries(withCode: UInt64(code))?.first else { return nil }
        print("[PhoneField] regionFromPrefix: text='\(rawText)' → code=\(code) → region=\(region)")
        return (region, code)
    }

    private static func phoneCode(forRegion region: String) -> Int? {
        for code in 1...999 {
            if phoneNumberKit.countries(withCode: UInt64(code))?.contains(region) == true {
                return code
            }
        }
        return nil
    }

    /// Attach a Done toolbar above the keyboard (number pad has no return key). Only set on UITextField subviews — PhoneNumberTextField may expose inputAccessoryView as get-only.
    private static func attachDoneToolbar(to view: UIView) {
        func makeToolbar(target: UIResponder) -> UIToolbar {
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let done = UIBarButtonItem(title: "Done", style: .done, target: target, action: #selector(UIResponder.resignFirstResponder))
            toolbar.items = [spacer, done]
            return toolbar
        }
        for subview in view.subviews {
            if let textField = subview as? UITextField {
                textField.inputAccessoryView = makeToolbar(target: textField)
            }
        }
        DispatchQueue.main.async {
            for subview in view.subviews {
                if let textField = subview as? UITextField {
                    textField.inputAccessoryView = makeToolbar(target: textField)
                }
            }
        }
    }

    private func syncFromView(_ view: PhoneNumberTextField, source: String) {
        let viewRegion = view.partialFormatter.defaultRegion
        let viewText = view.text ?? ""
        print("[PhoneField] 📍 \(source): view.defaultRegion=\(viewRegion), view.text='\(viewText)'")
        if viewRegion != region, let code = Self.phoneCode(forRegion: viewRegion) {
            print("[PhoneField] 📍 \(source): syncing from defaultRegion → \(viewRegion) +\(code)")
            onRegionChange?(viewRegion, code)
            if viewText.isEmpty || !viewText.hasPrefix("+\(code)") {
                text = "+\(code) "
            }
        } else if !viewText.isEmpty, let pair = Self.regionAndCodeFromPrefix(viewText), pair.region != region {
            print("[PhoneField] 📍 \(source): syncing from view.text → \(pair.region) +\(pair.code)")
            onRegionChange?(pair.region, pair.code)
            text = viewText
        }
    }

    var body: some View {
        styledField
    }

    private var styledField: some View {
        baseField
            .foregroundColor(Color.primaryText)
            .accentColor(Color.primaryGreen)
    }

    private var baseField: some View {
        iPhoneNumberField(nil as String?, text: $text, isEditing: $isEditing, formatted: true) { view in
            Self.attachDoneToolbar(to: view)
        }
        .formatted(true)
        .flagHidden(false)
        .flagSelectable(false)
        .prefixHidden(false)
        .defaultRegion(region)
        .onEditingBegan { view in
            syncFromView(view, source: "onEditingBegan")
        }
        .onEditingEnded { view in
            if !(view.text ?? "").isEmpty { showError = false }
            syncFromView(view, source: "onEditingEnded")
        }
            .onNumberChange { number in
                let currentText = self.$text.wrappedValue
                if !currentText.isEmpty { showError = false }
                if let n = number {
                    print("[PhoneField] 📍 text changed → valid number countryCode=+\(n.countryCode) national=\(n.nationalNumber) (user typed full number)")
                    onE164Change?("+" + String(n.countryCode) + String(n.nationalNumber))
                    if let regionCode = Self.phoneNumberKit.countries(withCode: n.countryCode)?.first {
                        onRegionChange?(regionCode, Int(n.countryCode))
                    }
                } else {
                    print("[PhoneField] 📍 text changed → number=nil, text='\(currentText)' (user typing or library set after country picker)")
                    onE164Change?("")
                    if let pair = Self.regionAndCodeFromPrefix(currentText) {
                        print("[PhoneField] → derived region from prefix: \(pair.region) +\(pair.code), calling onRegionChange")
                        onRegionChange?(pair.region, pair.code)
                    } else {
                        print("[PhoneField] → regionFromPrefix returned nil for '\(currentText)'")
                    }
                }
            }
            .onChange(of: isFocused) { _, new in
                print("[PhoneField] 📍 isFocused changed: \(new) (from parent)")
                isPhoneEditing = new
            }
    }
}
