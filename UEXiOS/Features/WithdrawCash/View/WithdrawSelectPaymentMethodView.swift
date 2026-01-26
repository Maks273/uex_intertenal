//
//  WithdrawSelectPaymentMethodView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawSelectPaymentMethodView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawCashViewModel
    @State private var searchText: String = ""
    
    private var filteredItems: [WithdrawalSettingItem] {
        guard !searchText.isEmpty else { return viewModel.availablePaymentMethods }
        return viewModel.availablePaymentMethods.filter {
            $0.label.localizedCaseInsensitiveContains(searchText) ||
            ($0.email?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.phone?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                SimpleSelectionListView(
                    title: "Choose payment method",
                    showsSearch: true,
                    searchText: $searchText,
                    selectedItem: $viewModel.selectedPaymentMethod,
                    items: filteredItems,
                    emptyText: "No payment methods available\nAdd a payment method to continue with your transaction.",
                    onClose: { router.pop() },
                    headerHorizontalPadding: 23,
                    headerVerticalPadding: 20
                ) { item, isSelected in
                PaymentMethodSelectionRowView(
                    title: item.label,
                    detail: item.email ?? item.phone,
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
        .onChange(of: viewModel.selectedPaymentMethod) { _, _ in
            router.pop()
        }
        .navigationBarHidden(true)
    }
}

struct WithdrawSelectPaymentMethodView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawSelectPaymentMethodView(viewModel: WithdrawCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

