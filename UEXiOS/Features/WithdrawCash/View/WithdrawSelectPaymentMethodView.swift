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
    
    private var filteredItems: [WithdrawalSettingItem] {
        viewModel.filteredPaymentMethods(searchText: viewModel.paymentMethodSearchText)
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
                    searchText: $viewModel.paymentMethodSearchText,
                    selectedItem: $viewModel.selectedPaymentMethod,
                    items: filteredItems,
                    emptyTitleText: viewModel.paymentMethodsEmptyTitleText,
                    emptySubTitleText: viewModel.paymentMethodsEmptySubTitleText,
                    onClose: { router.pop() },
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
                    viewModel.markPaymentMethodsNeedsRefreshOnAppear()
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
        .onAppear {
            Task { await viewModel.refreshPaymentMethodsIfNeededOnAppear() }
        }
        .task {
            await viewModel.ensurePaymentMethodsLoaded()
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

