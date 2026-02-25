//
//  WithdrawalSettingsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine

struct WithdrawalSettingsFilter: Identifiable, Equatable {
    let id: String
    let label: String
    let paymentMethodId: Int?

    static let all = WithdrawalSettingsFilter(
        id: "all",
        label: "All payment method",
        paymentMethodId: nil
    )
}

@MainActor class WithdrawalSettingsViewModel: ObservableObject {
    @Published var selectedFilter: WithdrawalSettingsFilter = .all
    @Published private(set) var methods: [WithdrawalSettingItem] = []
    @Published var selectedMethod: WithdrawalSettingItem?
    @Published var selectedWithdrawalType: CashPaymentMethodType?
    @Published var selectedPaymentMethod: WithdrawalPaymentMethodResponse?
    @Published var selectedCountry: CountryOption?
    
    // Form fields
    @Published var emailText: String = ""
    @Published var phoneText: String = ""
    @Published var zelleIdText: String = ""
    @Published var wiseTagText: String = ""
    @Published var accountNameText: String = ""
    @Published var accountNumberText: String = ""
    @Published var bankNameText: String = ""
    @Published var branchNameText: String = ""
    @Published var branchCityText: String = ""
    @Published var billingAddressText: String = ""
    @Published var swiftCodeText: String = ""
    
    @Published var showDeleteConfirm: Bool = false
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isSaving: Bool = false
    @Published var errorMessage: String? {
        didSet {
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                ToastManager.shared.show(type: .error, message: errorMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.errorMessage = nil
                }
            }
        }
    }
    
    @Published var successMessage: String? {
        didSet {
            if let successMessage = successMessage, !successMessage.isEmpty {
                ToastManager.shared.show(type: .success, message: successMessage)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.successMessage = nil
                }
            }
        }
    }
    
    @Published private(set) var availableCountries: [CountryOption] = []
    @Published private(set) var availablePaymentMethods: [WithdrawalPaymentMethodResponse] = []
    
    private let api: APIManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(api: APIManagerProtocol) {
        self.api = api
        $selectedMethod
            .compactMap { $0 }
            .removeDuplicates(by: { $0.id == $1.id })
            .sink { [weak self] method in
                guard let self else { return }
                self.selectedWithdrawalType = method.type
                self.emailText = method.email ?? ""
                self.phoneText = method.phone ?? ""
                self.zelleIdText = method.zelleId ?? ""
                self.wiseTagText = method.wiseTag ?? ""
                self.accountNameText = method.accountName ?? ""
                self.accountNumberText = method.accountNumber ?? ""
                self.bankNameText = method.bankName ?? ""
                self.branchNameText = method.branchName ?? ""
                self.branchCityText = method.branchCity ?? ""
                self.billingAddressText = method.billingAddress ?? ""
                self.swiftCodeText = method.swiftCode ?? ""
                
                if let countryId = method.country {
                    self.selectedCountry = self.availableCountries.first(where: { $0.countryId == countryId })
                } else {
                    self.selectedCountry = nil
                }
                if let match = self.availablePaymentMethods.first(where: { $0.id == method.paymentMethodId }) {
                    self.selectedPaymentMethod = match
                }
            }
            .store(in: &cancellables)

        $selectedPaymentMethod
            .compactMap { $0 }
            .removeDuplicates(by: { $0.id == $1.id })
            .sink { [weak self] method in
                guard let self else { return }
                let type = self.mapPaymentMethodType(method.label)
                self.selectedWithdrawalType = type
            }
            .store(in: &cancellables)
    }
    
    var filteredMethods: [WithdrawalSettingItem] {
        guard let paymentMethodId = selectedFilter.paymentMethodId else { return methods }
        return methods.filter { $0.paymentMethodId == paymentMethodId }
    }

    var availableFilters: [WithdrawalSettingsFilter] {
        let filters = availablePaymentMethods.map { method in
            WithdrawalSettingsFilter(
                id: "pm-\(method.id)",
                label: method.label,
                paymentMethodId: method.id
            )
        }
        return [WithdrawalSettingsFilter.all] + filters
    }

    var availableWithdrawalTypes: [CashPaymentMethodType] {
        guard !availablePaymentMethods.isEmpty else {
            return CashPaymentMethodType.allCases
        }
        var seen = Set<String>()
        return availablePaymentMethods.compactMap { method in
            guard let type = mapPaymentMethodType(method.label) else { return nil }
            guard seen.insert(type.rawValue).inserted else { return nil }
            return type
        }
    }
    
    var isFormValid: Bool {
        guard let type = selectedWithdrawalType else { return false }
        
        switch type {
        case .paypal:
            return !emailText.isEmpty && emailText.isValidEmail()
        case .zelle:
            return !zelleIdText.isEmpty
        case .wise:
            return !wiseTagText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .bank, .wire:
            return !accountNameText.isEmpty &&
                   !accountNumberText.isEmpty &&
                   !bankNameText.isEmpty &&
                   !branchNameText.isEmpty &&
                   !branchCityText.isEmpty &&
                   !billingAddressText.isEmpty &&
                   !swiftCodeText.isEmpty &&
                   selectedCountry != nil
        default:
            return false
        }
    }
    
    func loadData() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        do {
            async let methodsResponseTask = api.getFiatWithdrawalPaymentMethods()
            async let settingsResponseTask = api.getWithdrawalSettings()
            async let countriesResponseTask = api.getCountries()
            
            let methodsResponse = try await methodsResponseTask
            availablePaymentMethods = methodsResponse.data
            if selectedPaymentMethod == nil,
               let method = selectedMethod,
               let match = availablePaymentMethods.first(where: { $0.id == method.paymentMethodId }) {
                selectedPaymentMethod = match
            }
            
            let settingsResponse = try await settingsResponseTask
            methods = settingsResponse.data.map { mapSetting($0) }
            if let selected = selectedMethod,
               let updated = methods.first(where: { $0.id == selected.id }) {
                selectedMethod = updated
            }
            
            let countriesResponse = try await countriesResponseTask
            availableCountries = countriesResponse.data.compactMap { country in
                let name = country.name ?? country.shortName
                guard let name, !name.isEmpty else { return nil }
                return CountryOption(name: name, countryId: country.id)
            }
            if let selected = selectedCountry, selected.countryId == nil {
                if let match = availableCountries.first(where: { $0.name == selected.name }) {
                    selectedCountry = match
                }
            }
        } catch {
            errorMessage = "Failed to load withdrawal settings."
        }
    }

    func loadPaymentMethods() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let methodsResponse = try await api.getFiatWithdrawalPaymentMethods()
            availablePaymentMethods = methodsResponse.data
        } catch {
            errorMessage = "Failed to load payment methods."
        }
    }
    
    func createSetting() async -> Bool {
        guard let paymentMethodId = selectedPaymentMethodId else { return false }
        guard isFormValid else { return false }
        
        isSaving = true
        defer { isSaving = false }
        
        do {
            let request = CreateWithdrawalSettingRequest(
                paymentMethodId: paymentMethodId,
                metadata: buildMetadata()
            )
            let response = try await api.createWithdrawalSetting(request)
            let newItem = mapSetting(response.data)
            methods.append(newItem)
            selectedMethod = newItem
            successMessage = "Payment method added successfully."
            return true
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = "Failed to add payment method."
            }
            return false
        }
    }
    
    func updateSetting() async -> Bool {
        guard let selectedMethod else { return false }
        guard isFormValid else { return false }
        
        isSaving = true
        defer { isSaving = false }
        
        do {
            let request = UpdateWithdrawalSettingRequest(
                withdrawalsSettingId: selectedMethod.id,
                metadata: buildMetadata()
            )
            let response = try await api.updateWithdrawalSetting(request)
            let updated = mapSetting(response.data)
            if let index = methods.firstIndex(where: { $0.id == updated.id }) {
                methods[index] = updated
            }
            self.selectedMethod = updated
            successMessage = "Payment method updated successfully."
            return true
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = "Failed to update payment method."
            }
            return false
        }
    }
    
    func selectPaymentMethod(_ method: WithdrawalPaymentMethodResponse) {
        selectedPaymentMethod = method
        resetFormFields()
        
        let type = mapPaymentMethodType(method.label)
        selectedWithdrawalType = type
        
        print("Selected payment method: \(method.label), type: \(type?.rawValue ?? "nil")")
    }

    private func resetFormFields() {
        emailText = ""
        phoneText = ""
        zelleIdText = ""
        wiseTagText = ""
        accountNameText = ""
        accountNumberText = ""
        bankNameText = ""
        branchNameText = ""
        branchCityText = ""
        billingAddressText = ""
        swiftCodeText = ""
        selectedCountry = nil
    }
    
    func deleteSetting() async -> Bool {
        guard let selectedMethod else { return false }
        isSaving = true
        defer { isSaving = false }
        
        do {
            _ = try await api.deleteWithdrawalSetting(DeleteWithdrawalSettingRequest(withdrawalsSettingId: selectedMethod.id))
        } catch {
            if let apiError = error as? APIError {
                errorMessage = apiError.errorMessage
            } else {
                errorMessage = "Failed to delete payment method."
            }
            return false
        }
        
        methods.removeAll { $0.id == selectedMethod.id }
        self.selectedMethod = nil
        successMessage = "The payment method was deleted successfully."
        return true
    }

    func resetForNewMethod() {
        selectedMethod = nil
        selectedWithdrawalType = nil
        selectedPaymentMethod = nil
        selectedCountry = nil
        emailText = ""
        phoneText = ""
        zelleIdText = ""
        wiseTagText = ""
        accountNameText = ""
        accountNumberText = ""
        bankNameText = ""
        branchNameText = ""
        branchCityText = ""
        billingAddressText = ""
        swiftCodeText = ""
    }
    
    private var selectedPaymentMethodId: Int? {
        if let selectedPaymentMethod {
            return selectedPaymentMethod.id
        }
        guard let selectedWithdrawalType else { return nil }
        let lowercased = selectedWithdrawalType.rawValue.lowercased()
        let match = availablePaymentMethods.first { method in
            let label = method.label.lowercased()
            switch selectedWithdrawalType {
            case .bank:
                return label.contains("bank") || label.contains("wire")
            case .wire:
                return label.contains("wire")
            default:
                return label.contains(lowercased)
            }
        }
        return match?.id
    }
    
    private func mapSetting(_ response: WithdrawalSettingResponse) -> WithdrawalSettingItem {
        let data = response.paymentMethodData.data
        return WithdrawalSettingItem(
            id: response.id,
            paymentMethodId: response.paymentMethodData.paymentMethodId,
            label: response.paymentMethodData.label,
            img: response.paymentMethodData.img ?? "",
            email: data?.email,
            phone: data?.phone,
            zelleId: data?.zelleId,
            wiseTag: data?.wiseTag,
            accountName: data?.accountName,
            accountNumber: data?.accountNumber,
            bankName: data?.bankName,
            branchName: data?.bankBranchName,
            branchCity: data?.bankBranchCity,
            billingAddress: data?.bankBranchAddress,
            swiftCode: data?.swiftCode,
            country: data?.countryId
        )
    }
    
    private func mapPaymentMethodType(_ label: String) -> CashPaymentMethodType? {
        let lowercased = label.lowercased()
        if lowercased.contains("paypal") {
            return .paypal
        }
        if lowercased.contains("zelle") {
            return .zelle
        }
        if lowercased.contains("wise") {
            return .wise
        }
        if lowercased.contains("wire") {
            return .wire
        }
        if lowercased.contains("wire") || lowercased.contains("bank") {
            return .bank
        }
        if lowercased.contains("card") {
            return .card
        }
        if lowercased.contains("applepay") || lowercased.contains("apple pay") {
            return .applePay
        }
        if lowercased.contains("googlepay") || lowercased.contains("google pay") {
            return .googlePay
        }
        return nil
    }

    private func buildMetadata() -> WithdrawalSettingMetadata {
        switch selectedWithdrawalType {
        case .paypal:
            let emailValue = emailText.isEmpty ? nil : emailText
            return WithdrawalSettingMetadata(
                email: emailValue,
                phone: nil,
                zelleId: nil,
                accountName: nil,
                accountNumber: nil,
                bankName: nil,
                bankBranchName: nil,
                bankBranchCity: nil,
                bankBranchAddress: nil,
                swiftCode: nil,
                country: nil
            )
            
        case .zelle:
            let zelleIdValue = zelleIdText.isEmpty ? nil : zelleIdText
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                zelleId: zelleIdValue,
                accountName: nil,
                accountNumber: nil,
                bankName: nil,
                bankBranchName: nil,
                bankBranchCity: nil,
                bankBranchAddress: nil,
                swiftCode: nil,
                country: nil
            )
        case .wise:
            let wiseTagValue = wiseTagText.trimmingCharacters(in: .whitespacesAndNewlines)
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                zelleId: nil,
                accountName: nil,
                accountNumber: nil,
                bankName: nil,
                bankBranchName: nil,
                bankBranchCity: nil,
                bankBranchAddress: nil,
                swiftCode: nil,
                country: nil,
                wiseTag: wiseTagValue.isEmpty ? nil : wiseTagValue
            )
            
        case .bank, .wire:
            let countryValue: Int? = selectedCountry?.countryId
            
            let metadata = WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                zelleId: nil,
                accountName: accountNameText.isEmpty ? nil : accountNameText,
                accountNumber: accountNumberText.isEmpty ? nil : accountNumberText,
                bankName: bankNameText.isEmpty ? nil : bankNameText,
                bankBranchName: branchNameText.isEmpty ? nil : branchNameText,
                bankBranchCity: branchCityText.isEmpty ? nil : branchCityText,
                bankBranchAddress: billingAddressText.isEmpty ? nil : billingAddressText,
                swiftCode: swiftCodeText.isEmpty ? nil : swiftCodeText,
                country: countryValue
            )
            return metadata
        case .card, .applePay, .googlePay, .none:
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                zelleId: nil,
                accountName: nil,
                accountNumber: nil,
                bankName: nil,
                bankBranchName: nil,
                bankBranchCity: nil,
                bankBranchAddress: nil,
                swiftCode: nil,
                country: nil
            )
        }
    }
}
