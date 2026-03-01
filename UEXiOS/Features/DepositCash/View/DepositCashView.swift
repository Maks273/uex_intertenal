//
//  DepositCashView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositCashView: View {
    @EnvironmentObject var router: Router
    @StateObject var viewModel: DepositCashViewModel

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                content
                    .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
        .task {
            await viewModel.loadCurrencies()
        }
        .task(id: viewModel.selectedCurrencyId) {
            await viewModel.loadPaymentMethods(force: true, setPreference: false)
            await viewModel.loadFeesLimit()
        }
        .onChange(of: viewModel.selectedCurrency?.currencyId) { _, _ in
            Task { await viewModel.loadPaymentMethods(force: true, setPreference: false) }
        }
        .onChange(of: viewModel.amountText) { _, _ in
            Task { await viewModel.loadFeesLimit() }
        }
        .onChange(of: viewModel.selectedDepositPaymentMethod?.id) { _, _ in
            Task {
                if viewModel.isWireTransferDepositMethod(viewModel.selectedDepositPaymentMethod) {
                    await viewModel.loadWireTransferTypes()
                }
                await viewModel.loadFeesLimit()
            }
        }
        .onChange(of: viewModel.selectedWireTransferType) { _, _ in
            Task { await viewModel.loadFeesLimit() }
        }
        .toastable()
    }
    
    private var content: some View {
        VStack(spacing: 16) {
            UexNavigationView(title: "Deposit Cash") {
                router.pop()
            }
            .padding(.horizontal, 23)
            
            PaddedScrollView(
                ignoresSafeArea: false,
                verticalPadding: 0,
                horizontalPadding: 20
            ) {
                VStack(spacing: 18) {
                    SelectionFieldView(
                        title: "Choose payment method",
                        value: viewModel.selectedPaymentMethodTitle,
                        placeholder: "Payment method",
                        variant: .large
                    ) {
                        router.push(.depositCashSelectPaymentMethod(viewModel))
                    }
                    
                    if viewModel.isWireTransferDepositMethod(viewModel.selectedDepositPaymentMethod) {
                        SelectionFieldView(
                            title: "Transfer Type",
                            value: viewModel.selectedWireTransferType.map { viewModel.wireTransferTypeDisplayName($0) } ?? "—",
                            placeholder: "Choose transfer type",
                            variant: .large
                        ) {
                            Task {
                                await viewModel.loadWireTransferTypes()
                                await MainActor.run {
                                    router.push(.depositCashSelectTransferType(viewModel))
                                }
                            }
                        }
                    }
                    
                    SelectionFieldView(
                        title: "Choose currency",
                        value: viewModel.selectedCurrency?.code ?? "",
                        placeholder: "USD",
                        variant: .large
                    ) {
                        router.push(.depositCashSelectCurrency(viewModel))
                    }
                    
                    amountField
                    
                    KeyValueRowView(
                        title: "Total fee",
                        value: viewModel.feeText,
                        titleFont: .robotoRegular,
                        valueFont: .robotoRegular,
                        fontSize: .body,
                        showsDivider: false
                    )
                    
                    BottomSummaryContainer(title: "Total",
                                           value: viewModel.totalText)
                    .padding(.horizontal, -5)
                    
                    PrimaryActionButton(
                        title: "Review order",
                        systemImageName: "chevron.right",
                        isDisabled: !viewModel.isReviewOrderEnabled
                    ) {
                        Task {
                            let (canDeposit, message) = await viewModel.checkIfCanDeposit()
                            if canDeposit {
                                router.push(.depositCashConfirm(viewModel))
                            } else {
                                ToastManager.shared.show(type: .error, message: message ?? "")
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            }
        }
    }
        
    private var amountField: some View {
        AmountInputFieldView(
            amountText: $viewModel.amountText,
            title: "",
            currencyCode: viewModel.selectedCurrencyCode,
            showsMaxButton: false,
            onMax: {}
        )
        
    }
    
    private var feeOptions: [FeeOptionItem] {
        [
            FeeOptionItem(
                id: "uexc",
                title: FeePaymentOption.uexc.rawValue,
                isSelected: viewModel.selectedFeePayment == .uexc,
                onSelect: { viewModel.selectedFeePayment = .uexc }
            ),
            FeeOptionItem(
                id: "fiat",
                title: FeePaymentOption.usd.rawValue,
                isSelected: viewModel.selectedFeePayment == .usd,
                onSelect: { viewModel.selectedFeePayment = .usd }
            )
        ]
    }
}

struct DepositCashView_Previews: PreviewProvider {
    static var previews: some View {
        DepositCashView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

