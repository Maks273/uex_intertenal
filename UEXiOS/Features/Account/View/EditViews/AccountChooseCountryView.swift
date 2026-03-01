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

    @StateObject private var screenViewModel: AccountChooseCountryViewModel

    init(viewModel: AccountFlowViewModel) {
        self.viewModel = viewModel
        _screenViewModel = StateObject(wrappedValue: AccountChooseCountryViewModel(accountViewModel: viewModel))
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
                    searchText: $screenViewModel.searchText,
                    selectedItem: $screenViewModel.selectedCountry,
                    items: screenViewModel.filteredItems,
                    emptyTitleText: screenViewModel.didFinishInitialSetup ? "No countries available" : "Loading...",
                    emptySubTitleText: "",
                    onClose: { router.pop() },
                    headerVerticalPadding: 20
                ) { item, isSelected in
                    HStack {
                        Text(item.name)
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(.primaryText)
                        Spacer()
                        if isSelected {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.primaryText)
                        }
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
        .onChange(of: screenViewModel.selectedCountry) { _, newValue in
            screenViewModel.handleSelectionChange(newValue)
        }
        .onChange(of: screenViewModel.effect) { _, effect in
            guard let effect else { return }
            switch effect {
            case .dismiss:
                router.pop()
            }
            screenViewModel.consumeEffect()
        }
        .task {
            await screenViewModel.loadIfNeeded()
        }
    }
}
