//
//  AccountChooseCountryView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-02-04.
//

import SwiftUI

struct AccountChooseCountryView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: AccountFlowViewModel

    private struct CountryListItem: Identifiable, Equatable {
        let id: UUID
        let countryId: Int
        let name: String
    }

    @State private var searchText: String = ""
    @State private var availableCountries: [CountryListItem] = []
    @State private var didFinishInitialSetup: Bool = false
    @State private var initialCountryId: Int?

    private var filteredItems: [CountryListItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return availableCountries }
        return availableCountries.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private var header: some View {
        HStack {
            Text("Choose country")
                .customFont(font: .robotoBold, size: .title3)
                .foregroundStyle(.primaryText)

            Spacer()

            Button {
                router.pop()
            } label: {
                Image(.closeIc)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFill()
                    .foregroundStyle(.primaryGrayIcons)
                    .frame(width: 16, height: 16)
                    .padding(12.5)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 10)
    }

    private func selectCountry(_ item: CountryListItem) {
        guard didFinishInitialSetup else { return }
        guard item.countryId != initialCountryId else {
            router.pop()
            return
        }

        Task {
            await MainActor.run {
                router.pop()
            }
            _ = await viewModel.savePersonalInformation(countryId: item.countryId)
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                header

                UexSearchBar(searchText: $searchText)
                    .padding(.horizontal, 20)

                if availableCountries.isEmpty {
                    VStack(spacing: 8) {
                        Text("Loading...")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                            .padding(.top, 30)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(filteredItems) { item in
                            Button {
                                selectCountry(item)
                            } label: {
                                HStack {
                                    Text(item.name)
                                        .customFont(font: .robotoRegular, size: .headline)
                                        .foregroundStyle(.primaryText)
                                    Spacer()
                                    if item.countryId == initialCountryId {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryText)
                                    }
                                }
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.visible)
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .navigationBarHidden(true)
        .task {
            if availableCountries.isEmpty {
                let raw = await viewModel.fetchAvailableCountries()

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

                let currentId = viewModel.user.profile?.country?.id
                await MainActor.run {
                    availableCountries = items
                    initialCountryId = currentId
                    didFinishInitialSetup = true
                }
            }
        }
    }
}

#Preview {
    let user = UserResponse(
        id: 22585,
        email: "maks.p@qtech.nyc",
        firstName: "Maksym",
        lastName: "Paidych",
        fullName: "Maksym Paidych",
        phone: nil,
        isAddressVerified: false,
        isIdentityVerified: false,
        isSubVerified: false,
        profile: UserProfile(
            id: 566,
            is2faEnabled: false,
            isTxn2faEnabled: false,
            emailVerification: false,
            defaultCurrency: "1",
            country: Country(id: 226, name: "United States", shortName: "US", iso3: "USA", numberCode: 840, phoneCode: 1),
            state: nil,
            city: nil,
            address1: nil,
            address2: nil,
            zipCode: nil,
            confirmResident: nil,
            accreditationFile: nil,
            isExistAddress: nil
        ),
        verification: nil,
        picture: nil,
        pictureThumb: nil,
        type: "user",
        applicantId: "",
        totalVolumes: "0",
        nameMismatchAttempts: nil
    )

    AccountChooseCountryView(viewModel: AccountFlowViewModel(user: user, api: MockApiManager()))
        .environmentObject(Router())
}

