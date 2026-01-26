//
//  ChooseWithdrawalTypeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct ChooseWithdrawalTypeView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawalSettingsViewModel
    @State private var searchText: String = ""
    
    var body: some View {
        SimpleSelectionListView(
            title: "Choose withdrawal type",
            showsSearch: false,
            searchText: $searchText,
            selectedItem: Binding(
                get: { viewModel.selectedWithdrawalType.map { SelectionTypeWrapper(type: $0) } },
                set: { viewModel.selectedWithdrawalType = $0?.type }
            ),
            items: viewModel.availableWithdrawalTypes.map { SelectionTypeWrapper(type: $0) },
            emptyTitleText: "No withdrawal types available",
            emptySubTitleText: "",
            onClose: { router.pop() }
        ) { item, isSelected in
            HStack {
                Text(item.type.rawValue)
                    .customFont(font: .robotoRegular, size: .headline)
                    .foregroundStyle(.primaryText)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.primaryGreen)
                }
            }
            .padding(.vertical, 14)
        }
        .onChange(of: viewModel.selectedWithdrawalType) { _, _ in
            router.pop()
        }
    }
}

private struct SelectionTypeWrapper: Identifiable, Equatable {
    let type: CashPaymentMethodType
    var id: String { type.rawValue }
}

struct ChooseWithdrawalTypeView_Previews: PreviewProvider {
    static var previews: some View {
        ChooseWithdrawalTypeView(viewModel: WithdrawalSettingsViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

