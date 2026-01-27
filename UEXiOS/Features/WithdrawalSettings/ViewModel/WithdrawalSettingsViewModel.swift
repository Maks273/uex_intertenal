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
    @Published var emailText: String = ""
    @Published var phoneText: String = ""
    @Published var accountHolderText: String = ""
    @Published var accountNumberText: String = ""
    @Published var bankNameText: String = ""
    @Published var swiftCodeText: String = ""
    @Published var showDeleteConfirm: Bool = false
    @Published var showDeleteSuccessAlert: Bool = false
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isSaving: Bool = false
    @Published var errorMessage: String?
    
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
                self.accountHolderText = method.accountHolderName ?? ""
                self.accountNumberText = method.accountNumber ?? ""
                self.bankNameText = method.bankName ?? ""
                self.swiftCodeText = method.swiftCode ?? ""
                if let countryId = method.countryId,
                   let match = self.availableCountries.first(where: { $0.countryId == countryId }) {
                    self.selectedCountry = match
                } else if let countryName = method.countryName, !countryName.isEmpty {
                    self.selectedCountry = CountryOption(name: countryName, countryId: method.countryId)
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
                self.selectedWithdrawalType = self.mapPaymentMethodType(method.label)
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
            return true
        } catch {
            errorMessage = "Failed to add payment method."
            return false
        }
    }
    
    func updateSetting() async -> Bool {
        guard let selectedMethod else { return false }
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
            return true
        } catch {
            errorMessage = "Failed to update payment method."
            return false
        }
    }
    
    func deleteSetting() async -> Bool {
        guard let selectedMethod else { return false }
        isSaving = true
        defer { isSaving = false }
        
        do {
            _ = try await api.deleteWithdrawalSetting(DeleteWithdrawalSettingRequest(withdrawalsSettingId: selectedMethod.id))
            methods.removeAll { $0.id == selectedMethod.id }
            self.selectedMethod = nil
            showDeleteSuccessAlert = true
            return true
        } catch {
            errorMessage = "Failed to delete payment method."
            return false
        }
    }

    func resetForNewMethod() {
        selectedMethod = nil
        selectedWithdrawalType = nil
        selectedPaymentMethod = nil
        selectedCountry = nil
        emailText = ""
        phoneText = ""
        accountHolderText = ""
        accountNumberText = ""
        bankNameText = ""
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
        let emailValue = response.paymentMethodData.data?.email ?? response.paymentMethodData.data?.zelleId
        return WithdrawalSettingItem(
            id: response.id,
            paymentMethodId: response.paymentMethodData.paymentMethodId,
            label: response.paymentMethodData.label,
            img: response.paymentMethodData.img,
            email: emailValue,
            phone: response.paymentMethodData.data?.phone,
            accountHolderName: response.paymentMethodData.data?.accountHolderName,
            accountNumber: response.paymentMethodData.data?.accountNumber,
            bankName: response.paymentMethodData.data?.bankName,
            swiftCode: response.paymentMethodData.data?.swiftCode,
            countryId: response.paymentMethodData.data?.countryId,
            countryName: response.paymentMethodData.data?.countryName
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
        if lowercased.contains("wire") || lowercased.contains("bank") {
            return .bank
        }
        if lowercased.contains("card") {
            return .card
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
                accountHolderName: nil,
                accountNumber: nil,
                bankName: nil,
                swiftCode: nil,
                countryId: nil
            )
        case .zelle:
            let emailValue = emailText.isEmpty ? nil : emailText
            let phoneValue = phoneText.isEmpty ? nil : phoneText
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                zelleId: phoneValue ?? emailValue,
                accountHolderName: nil,
                accountNumber: nil,
                bankName: nil,
                swiftCode: nil,
                countryId: nil
            )
        case .bank, .wire:
            let numberValue = accountNumberText.isEmpty ? nil : accountNumberText
            let bankValue = bankNameText.isEmpty ? nil : bankNameText
            let swiftValue = swiftCodeText.isEmpty ? nil : swiftCodeText
            let countryValue = selectedCountry?.countryId
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                accountHolderName: nil,
                accountNumber: numberValue,
                bankName: bankValue,
                swiftCode: swiftValue,
                countryId: countryValue
            )
        case .card, .none:
            return WithdrawalSettingMetadata(
                email: nil,
                phone: nil,
                accountHolderName: nil,
                accountNumber: nil,
                bankName: nil,
                swiftCode: nil,
                countryId: nil
            )
        }
    }
}

