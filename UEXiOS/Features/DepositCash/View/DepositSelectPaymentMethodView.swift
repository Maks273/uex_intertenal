//
//  DepositSelectPaymentMethodView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositSelectPaymentMethodView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    @State private var searchText: String = ""
    
    private var filteredItems: [CashPaymentMethod] {
        guard !searchText.isEmpty else { return viewModel.availablePaymentMethods }
        return viewModel.availablePaymentMethods.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            SimpleSelectionListView(
                title: "Choose payment method",
                showsSearch: true,
                searchText: $searchText,
                selectedItem: $viewModel.selectedPaymentMethod,
                items: filteredItems,
                emptyTitleText: "No payment methods available",
                emptySubTitleText: "Add a payment method to continue with your transaction.",
                onClose: { router.pop() }
            ) { item, isSelected in
                HStack(spacing: 12) {
                    PaymentMethodCardView(method: item)
                        .frame(maxWidth: .infinity)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.primaryGreen)
                    }
                }
                .padding(.vertical, 4)
            }
            
            Button {
                router.push(.withdrawalSettings(WithdrawalSettingsViewModel(api: viewModel.api)))
            } label: {
                Text("+ Add payment method")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary(fontSize: .body))
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .onChange(of: viewModel.selectedPaymentMethod) { _, _ in
            router.pop()
        }
    }
}

struct DepositSelectPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        DepositSelectPaymentMethodView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

