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
                        if let method = viewModel.selectedPaymentMethod {
                            PaymentMethodCardView(
                                method: CashPaymentMethod(
                                    id: method.displayMethod.id,
                                    type: method.displayMethod.type,
                                    title: "",
                                    subtitle: method.displayMethod.subtitle,
                                    detail: method.displayMethod.detail
                                ),
                                imageURL: method.logoUrl
                            )
                        }
                        
                        if viewModel.selectedPaymentMethod?.type == .wire {
                            wireTransferDetails
                        }
                        
                        if viewModel.selectedPaymentMethod?.type == .zelle {
                            zelleEmailToSendSection
                            zelleTopNotes
                        }
                        
                        KeyValueListView(backgroundColor: .clear) {
                            KeyValueRowView(title: "Payment Method", value: viewModel.selectedPaymentMethod?.label ?? "-")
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
                            print("[DepositCashConfirmView] Confirm & Deposit tapped")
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
            if viewModel.selectedPaymentMethod?.type == .wire, viewModel.wireTransferTypes.isEmpty {
                Task { await viewModel.loadWireTransferTypes() }
            }
        }
        .onChange(of: viewModel.confirmWebViewURL) { _, newValue in
            print("[DepositCashConfirmView] onChange(confirmWebViewURL) newValue=\(newValue?.absoluteString ?? "nil")")
            if let url = newValue {
                print("[DepositCashConfirmView] setting presentURL for \(url.absoluteString)")
                presentURL = IdentifiableURL(url: url)
                print("[DepositCashConfirmView] presentURL set, presentURL != nil: \(presentURL != nil)")
            }
        }
        .onChange(of: presentURL) { _, newValue in
            print("[DepositCashConfirmView] onChange(presentURL) presentURL != nil: \(newValue != nil)")
        }
        .fullScreenCover(item: $presentURL) { item in
            let _ = print("[DepositCashConfirmView] fullScreenCover content building for url=\(item.url.absoluteString)")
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

    private func wireTransferTypeDisplayName(_ value: String) -> String {
        value.replacingOccurrences(of: "_", with: " ").capitalized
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
        Group {
            if let method = viewModel.selectedPaymentMethod {
                VStack(alignment: .leading, spacing: 12) {
                    Text("To add funds, send a wire from your bank to UEX using the details below:")
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .padding(.horizontal, 10)
                    
                    KeyValueListView(backgroundColor: .white.opacity(0.1)) {
                        KeyValueRowView(title: "Recipient Name", value: method.accountName ?? "-", titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                        KeyValueRowView(title: "Recipient Address", value: method.billingAddress ?? "-", titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                        KeyValueRowView(title: "Account Number", value: method.accountNumber ?? "-", titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                        KeyValueRowView(title: "Bank Country", value: wireTransferCountryName(for: method.country), titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                        KeyValueRowView(title: "Bank Name", value: method.bankName ?? "-", titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                        KeyValueRowView(title: "Swift Code", value: method.swiftCode ?? "-", titleFont: .robotoRegular, fontSize: .body, showCopyButton: true)
                    }
                    
                    wireTransferNotes
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func wireTransferCountryName(for countryId: Int?) -> String {
        guard let countryId,
              let c = viewModel.availableCountries.first(where: { $0.id == countryId }) else { return "-" }
        if let n = c.name, !n.isEmpty { return n }
        if let s = c.shortName, !s.isEmpty { return s }
        return "-"
    }
    
    
    private var wireTransferNotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading) {
                Text("* Wire transfers only:")
                    .customFont(font: .robotoBold, size: .footnote)
                    .foregroundStyle(.primaryBlue)
                Text("Please do not send funds via ACH. An actual wire transfer must be submitted.")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.primaryBlue)
                    .padding(.leading, 7)
            }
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

private func previewPaymentMethod(
    id: Int = 1,
    paymentMethodId: Int = 23,
    label: String,
    email: String? = nil,
    zelleId: String? = nil,
    bankName: String? = nil,
    accountName: String? = nil
) -> WithdrawalSettingItem {
    WithdrawalSettingItem(
        id: id,
        paymentMethodId: paymentMethodId,
        label: label,
        img: "",
        email: email,
        phone: nil,
        zelleId: zelleId,
        wiseTag: nil,
        accountName: accountName,
        accountNumber: nil,
        bankName: bankName,
        branchName: nil,
        branchCity: nil,
        billingAddress: nil,
        swiftCode: nil,
        country: nil
    )
}

struct DepositCashConfirmView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            confirmPreview(
                method: previewPaymentMethod(label: "Visa / Mastercard", email: "card@example.com"),
                name: "Card (Visa / Mastercard)"
            )
            confirmPreview(
                method: previewPaymentMethod(label: "PayPal Standard", email: "user@gmail.com"),
                name: "PayPal"
            )
            confirmPreview(
                method: previewPaymentMethod(label: "Zelle", zelleId: "user@zelle.com"),
                name: "Zelle"
            )
            wireConfirmPreview(name: "Wire Transfer")
        }
        .previewLayout(.sizeThatFits)
    }

    private static func confirmPreview(method: WithdrawalSettingItem, name: String) -> some View {
        let vm = DepositCashViewModel(api: MockApiManager())
        vm.selectedPaymentMethod = method
        vm.selectedCurrency = vm.availableCurrencies.first
        return DepositCashConfirmView(viewModel: vm)
            .environmentObject(Router())
            .previewDisplayName(name)
    }

    private static func wireConfirmPreview(name: String) -> some View {
        let vm = DepositCashViewModel(api: MockApiManager())
        vm.selectedPaymentMethod = previewPaymentMethod(
            label: "Wire Transfer",
            bankName: "Bank of America",
            accountName: "Quanta Tech"
        )
        vm.selectedCurrency = vm.availableCurrencies.first
        vm.wireTransferTypes = ["ach", "swift", "sepa"]
        vm.selectedWireTransferType = "ach"
        return DepositCashConfirmView(viewModel: vm)
            .environmentObject(Router())
            .previewDisplayName(name)
    }
}

