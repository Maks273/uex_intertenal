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
    
    var body: some View {
        VStack(spacing: 16) {
            SimpleSelectionListView(
                title: "Choose payment method",
                showsSearch: true,
                searchText: $viewModel.paymentMethodSearchText,
                selectedItem: $viewModel.selectedPaymentMethod,
                items: viewModel.filteredPaymentMethods,
                emptyTitleText: "No payment methods available",
                emptySubTitleText: "Add a payment method to continue with your transaction.",
                onClose: { router.pop() }
            ) { item, isSelected in
                PaymentMethodSelectionRowView(
                    title: viewModel.paymentMethodTitle(for: item),
                    detail: viewModel.paymentMethodDetail(for: item),
                    isSelected: isSelected
                )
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
        .onAppear {
            Task {
                await viewModel.loadPaymentMethods(force: true)
            }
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

