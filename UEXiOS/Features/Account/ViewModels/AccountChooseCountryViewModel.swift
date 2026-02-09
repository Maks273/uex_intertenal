//
//  AccountChooseCountryViewModel.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-09.
//

import Foundation
import Combine


@MainActor
final class AccountChooseCountryViewModel: ObservableObject {
    struct CountryListItem: Identifiable, Equatable {
        let id: UUID
        let countryId: Int
        let name: String
    }

    enum Effect: Equatable {
        case dismiss
    }

    @Published var searchText: String = ""
    @Published private(set) var availableCountries: [CountryListItem] = []
    @Published var selectedCountry: CountryListItem?
    @Published private(set) var didFinishInitialSetup: Bool = false
    @Published var effect: Effect?

    private let accountViewModel: AccountFlowViewModel
    private var initialCountryId: Int?
    private var hasLoaded: Bool = false
    private var suppressSelectionChange: Bool = false

    init(accountViewModel: AccountFlowViewModel) {
        self.accountViewModel = accountViewModel
    }

    var filteredItems: [CountryListItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return availableCountries }
        return availableCountries.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true

        let raw = await accountViewModel.fetchAvailableCountries()

        // Avoid SwiftUI crashes from duplicated Identifiable ids (e.g. when id decoding fails → 0).
        var seenIds = Set<Int>()
        let items: [CountryListItem] = raw.compactMap { country in
            let id = country.id
            guard id != 0, !seenIds.contains(id) else { return nil }
            seenIds.insert(id)

            let name = (country.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { return nil }

            return CountryListItem(id: UUID(), countryId: id, name: name)
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        let currentId = accountViewModel.user.profile?.country?.id

        availableCountries = items
        initialCountryId = currentId

        // Set initial selection without triggering "close" logic.
        suppressSelectionChange = true
        selectedCountry = items.first(where: { $0.countryId == currentId })
        didFinishInitialSetup = true
        DispatchQueue.main.async { [weak self] in
            self?.suppressSelectionChange = false
        }
    }

    func handleSelectionChange(_ newValue: CountryListItem?) {
        guard didFinishInitialSetup else { return }
        guard !suppressSelectionChange else { return }
        guard let newValue else { return }

        // Close immediately; if country changed, save in background.
        effect = .dismiss

        guard newValue.countryId != initialCountryId else { return }
        Task { [accountViewModel] in
            _ = await accountViewModel.savePersonalInformation(countryId: newValue.countryId)
        }
    }

    func consumeEffect() {
        effect = nil
    }
}

