//
//  WithdrawalSettingsViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import Foundation
import Combine

enum WithdrawalSettingsFilter: String, CaseIterable, Identifiable {
    case all = "All payment method"
    case paypal = "PayPal"
    case zelle = "Zelle"
    case bank = "Bank"
    
    var id: String { rawValue }
}

@MainActor class WithdrawalSettingsViewModel: ObservableObject {
    @Published var selectedFilter: WithdrawalSettingsFilter = .all
    @Published private(set) var methods: [WithdrawalSettingItem] = []
    @Published var selectedMethod: WithdrawalSettingItem?
    @Published var selectedWithdrawalType: CashPaymentMethodType?
    @Published var selectedCountry: CountryOption?
    @Published var emailText: String = ""
    @Published var phoneText: String = ""
    @Published var accountHolderText: String = ""
    @Published var accountNumberText: String = ""
    @Published var bankNameText: String = ""
    @Published var swiftCodeText: String = ""
    @Published var showDeleteConfirm: Bool = false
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
            }
            .store(in: &cancellables)
    }
    
    var filteredMethods: [WithdrawalSettingItem] {
        switch selectedFilter {
        case .all:
            return methods
        case .paypal:
            return methods.filter { $0.type == .paypal }
        case .zelle:
            return methods.filter { $0.type == .zelle }
        case .bank:
            return methods.filter { $0.type == .bank }
        }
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
            
            let settingsResponse = try await settingsResponseTask
            methods = settingsResponse.data.map { mapSetting($0) }
            
            let countriesResponse = try await countriesResponseTask
            availableCountries = countriesResponse.data.compactMap { country in
                let name = country.name ?? country.shortName
                guard let name, !name.isEmpty else { return nil }
                return CountryOption(name: name)
            }
            if selectedCountry == nil {
                selectedCountry = availableCountries.first
            }
        } catch {
            errorMessage = "Failed to load withdrawal settings."
        }
    }
    
    func createSetting() async -> Bool {
        guard let paymentMethodId = selectedPaymentMethodId else { return false }
        isSaving = true
        defer { isSaving = false }
        
        do {
            let request = CreateWithdrawalSettingRequest(
                paymentMethodId: paymentMethodId,
                metadata: WithdrawalSettingMetadata(email: emailText, phone: phoneText)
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
                metadata: WithdrawalSettingMetadata(email: emailText, phone: phoneText)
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
            return true
        } catch {
            errorMessage = "Failed to delete payment method."
            return false
        }
    }
    
    private var selectedPaymentMethodId: Int? {
        guard let selectedWithdrawalType else { return nil }
        let lowercased = selectedWithdrawalType.rawValue.lowercased()
        let match = availablePaymentMethods.first { method in
            let label = method.label.lowercased()
            switch selectedWithdrawalType {
            case .bank:
                return label.contains("bank") || label.contains("wire")
            default:
                return label.contains(lowercased)
            }
        }
        return match?.id
    }
    
    private func mapSetting(_ response: WithdrawalSettingResponse) -> WithdrawalSettingItem {
        WithdrawalSettingItem(
            id: response.id,
            paymentMethodId: response.paymentMethodData.paymentMethodId,
            label: response.paymentMethodData.label,
            img: response.paymentMethodData.img,
            email: response.paymentMethodData.data?.email,
            phone: response.paymentMethodData.data?.phone
        )
    }
    
    private func mapPaymentMethodType(_ label: String) -> CashPaymentMethodType? {
        let lowercased = label.lowercased()
        if lowercased.contains("wire") || lowercased.contains("bank") {
            return .bank
        }
        if lowercased.contains("paypal") {
            return .paypal
        }
        if lowercased.contains("zelle") {
            return .zelle
        }
        if lowercased.contains("card") {
            return .card
        }
        return nil
    }
}

