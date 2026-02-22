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
    @State private var didPopOnSelection = false

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
            VStack(spacing: 16) {
                SimpleSelectionListView(
                    title: "Choose payment method",
                    showsSearch: true,
                    searchText: $viewModel.paymentMethodSearchText,
                    selectedItem: $viewModel.selectedPaymentMethod,
                    items: viewModel.filteredPaymentMethods,
                    emptyTitleText: "No payment methods available",
                    emptySubTitleText: "Add a payment method to continue with your transaction.",
                    onClose: { DispatchQueue.main.async { router.pop() } },
                    headerHorizontalPadding: 23,
                    headerVerticalPadding: 20
                ) { item, isSelected in
                    PaymentMethodSelectionRowView(
                        title: viewModel.paymentMethodTitle(for: item),
                        detail: viewModel.paymentMethodDetail(for: item),
                        isSelected: isSelected
                    )
                }
                
                AddPaymentMethodButton(title: "+ Add payment method") {
                    router.push(.withdrawalSettings(WithdrawalSettingsViewModel(api: viewModel.api)))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 57)
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .ignoresSafeArea(edges: .bottom)
        }
        .onAppear {
            Task {
                await viewModel.loadPaymentMethods(force: true, setPreference: false)
            }
        }
        .onChange(of: viewModel.selectedPaymentMethod) { _, newValue in
            guard newValue != nil, !didPopOnSelection else { return }
            didPopOnSelection = true
            DispatchQueue.main.async { router.pop() }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

struct DepositSelectPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        DepositSelectPaymentMethodView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}
