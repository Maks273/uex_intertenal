//
//  DepositCashConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

private struct IdentifiableURL: Identifiable, Equatable {
    let id = UUID()
    let url: URL

    static func == (lhs: IdentifiableURL, rhs: IdentifiableURL) -> Bool {
        lhs.url == rhs.url
    }
}

struct DepositCashConfirmView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    @State private var presentURL: IdentifiableURL?

    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                UexNavigationView(title: "Confirm Your Deposit") {
                    router.pop()
                }
                .padding(.horizontal, 23)
                
                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(spacing: 18) {
                        if let method = viewModel.selectedDepositMethodAsCashPaymentMethod {
                            PaymentMethodCardView(
                                method: method,
                                imageURL: nil
                            )
                        }
                        
                        if viewModel.isWireTransferDepositMethod(viewModel.selectedDepositPaymentMethod) {
                            wireTransferDetails
                        }
                        
                        if viewModel.isZelleDepositMethod(viewModel.selectedDepositPaymentMethod) {
                            zelleEmailToSendSection
                            zelleTopNotes
                        }
                        
                        KeyValueListView(backgroundColor: .clear) {
                            KeyValueRowView(title: "Payment Method", value: viewModel.selectedDepositPaymentMethod?.name ?? "—")
                            KeyValueRowView(title: "Deposit Amount", value: viewModel.totalText)
                            KeyValueRowView(title: "Fee", value: viewModel.feeText, showsDivider: false)
                            BottomSummaryContainer(title: "Total", value: viewModel.totalText)
                                .padding(.horizontal, -10)
                        }
                        
                        infoNotes
                        
                        PrimaryActionButton(
                            title: "Confirm & Deposit",
                            loadingState: viewModel.isConfirmUrlLoading ? .loading : nil
                        ) {
                            Task { await viewModel.requestConfirmUrl() }
                        }
                        .padding(.top, 8)
                        Spacer(minLength: 20)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .padding(.top, 35)
        .task {
            await viewModel.loadFeesLimit()
        }
        .onAppear {
            if viewModel.isWireTransferDepositMethod(viewModel.selectedDepositPaymentMethod), viewModel.wireTransferTypes.isEmpty {
                Task { await viewModel.loadWireTransferTypes() }
            }
        }
        .onChange(of: viewModel.confirmWebViewURL) { _, newValue in
            if let url = newValue { presentURL = IdentifiableURL(url: url) }
        }
        .fullScreenCover(item: $presentURL) { item in
            DepositConfirmWebView(
                url: item.url,
                onBack: {
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                },
                onPaymentSuccess: {
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                    viewModel.depositCompleted = true
                    router.push(.depositCashComplete(viewModel))
                },
                onPaymentError: { message in
                    presentURL = nil
                    viewModel.confirmWebViewURL = nil
                    ToastManager.shared.show(type: .error, message: message)
                }
            )
            .environmentObject(router)
        }
        .toastable()
    }

    private var infoNotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("* Deposited funds will be immediately available for crypto purchases")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryBlue)
            Text("* However, withdrawals (in fiat or crypto) equivalent to the deposited amount will be on hold until the bank transaction is fully cleared (3-5 days depending on your bank)")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 15)
        .padding(.top, -20)
    }

    private var zelleEmailToSendSection: some View {
        HStack(spacing: 8) {
            Text("Email to\nsend funds:")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            Spacer()
            
            HStack(spacing: 0) {
                Text(viewModel.zelleSelectedMethodDisplay ?? "")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                Button {
                    viewModel.copyZelleDepositEmail()
                } label: {
                    Image(.copyIc)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.primaryGrayIcons)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var zelleTopNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("* Transfer the amount specified in “Total” to the details below and after your funds have been sent click on the button to confirm the transfer.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.primaryBlue)
            Text("* After that we will verify the transfer and the amount will be credited to your account.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 15)
        
    }
    
    private var wireTransferDetails: some View {
        VStack(alignment: .leading, spacing: 12) {

            KeyValueListView(backgroundColor: .white.opacity(0.1)) {
                let rows = viewModel.wireTransferDetailRows()
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    KeyValueRowView(
                        title: row.title,
                        value: row.value,
                        titleFont: .robotoRegular,
                        fontSize: .body,
                        showsDivider: index < rows.count - 1,
                        showCopyButton: true
                    )
                }
            }

            WarningBannerView(
                text: "To add funds, send a wire from your bank to UEX US using the details below:",
                style: .regular
            )

            wireTransferNotes
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var wireTransferNotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("* Processing time:")
                    .customFont(font: .robotoBold, size: .footnote)
                    .foregroundStyle(.secondaryText)
                Text("Funds will usually be credited to your UEX US account on the same day if submitted before 1pm PT. Otherwise, funds will be credited on the next business day.")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
                    .padding(.leading, 7)
            }
            Text("* We'll email you when the transfer is complete.")
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 15)
    }
}

struct DepositCashConfirmView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            confirmPreview(method: DepositPaymentMethodItem(id: 2, name: "Visa / Mastercard", alias: "visa/mastercard"), name: "Card")
            confirmPreview(method: DepositPaymentMethodItem(id: 3, name: "Paypal", alias: "paypal"), name: "PayPal")
            confirmPreview(method: DepositPaymentMethodItem(id: 12, name: "Zelle", alias: "zelle"), name: "Zelle")
            wireConfirmPreview(name: "Wire Transfer")
        }
        .previewLayout(.sizeThatFits)
    }

    private static func confirmPreview(method: DepositPaymentMethodItem, name: String) -> some View {
        let vm = DepositCashViewModel(api: MockApiManager(), userEmail: "user@example.com")
        vm.selectedDepositPaymentMethod = method
        vm.selectedCurrency = vm.availableCurrencies.first
        return DepositCashConfirmView(viewModel: vm)
            .environmentObject(Router())
            .previewDisplayName(name)
    }

    private static func wireConfirmPreview(name: String) -> some View {
        let vm = DepositCashViewModel(api: MockApiManager())
        vm.selectedDepositPaymentMethod = DepositPaymentMethodItem(id: 19, name: "Wire Transfer", alias: "wiretransfer")
        vm.selectedCurrency = vm.availableCurrencies.first
        vm.wireTransferTypes = ["usa_domestic", "international"]
        vm.selectedWireTransferType = "usa_domestic"
        return DepositCashConfirmView(viewModel: vm)
            .environmentObject(Router())
            .previewDisplayName(name)
    }
}

