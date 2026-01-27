//
//  ChooseCountryView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct ChooseCountryView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawalSettingsViewModel
    @State private var searchText: String = ""
    
    private var filteredItems: [CountryOption] {
        guard !searchText.isEmpty else { return viewModel.availableCountries }
        return viewModel.availableCountries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                SimpleSelectionListView(
                    title: "Choose country",
                    showsSearch: true,
                    searchText: $searchText,
                    selectedItem: $viewModel.selectedCountry,
                    items: filteredItems,
                    emptyTitleText: "No countries available",
                    emptySubTitleText: "",
                    onClose: { router.pop() },
                    headerVerticalPadding: 20
                ) { item, isSelected in
                    HStack {
                        Text(item.name)
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(.primaryText)
                        Spacer()
                    }
                    .padding(.vertical, 14)
                }
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .navigationBarHidden(true)
        .onChange(of: viewModel.selectedCountry) { _, _ in
            router.pop()
        }
    }
}

struct ChooseCountryView_Previews: PreviewProvider {
    static var previews: some View {
        ChooseCountryView(viewModel: WithdrawalSettingsViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

