//
//  DepositCashConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct DepositCashConfirmView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    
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
                            PaymentMethodCardView(method: method.displayMethod, imageURL: method.logoUrl)
                        }
                        
                        KeyValueListView {
                            KeyValueRowView(title: "Payment Method", value: viewModel.selectedPaymentMethod?.label ?? "-")
                            KeyValueRowView(title: "Deposit Amount", value: viewModel.totalText)
                            KeyValueRowView(title: "Fee", value: viewModel.feeText)
                            KeyValueRowView(
                                title: "Total",
                                value: viewModel.totalText,
                                titleColor: .primaryBlue,
                                valueColor: .primaryBlue,
                                showsDivider: false,
                                isHighlighted: true
                            )
                        }
                        
                        if viewModel.selectedPaymentMethod?.type == .wire {
                            wireTransferDetails
                        } else {
                            infoNotes
                        }
                        
                        Button {
                            router.push(.depositCashComplete(viewModel))
                        } label: {
                            Text("Confirm & Deposit")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.primary)
                        .padding(.top, 8)
                        
                        Spacer(minLength: 20)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .padding(.top, 35)
    }
    
    private var infoNotes: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("• Deposited funds will be immediately available for crypto purchases")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
            Text("• However, withdrawals (in fiat or crypto) equivalent to the deposited amount will be on hold until the bank transaction is fully cleared (3-5 days depending on your bank)")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var wireTransferDetails: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("To add funds, send a wire from your bank to UEX using the details below:")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
            
            KeyValueListView {
                KeyValueRowView(title: "Recipient Name", value: "Quanta Tech Systems LLC")
                KeyValueRowView(title: "Recipient Address", value: "222 Broadway, New York, NY 10038")
                KeyValueRowView(title: "Account Number", value: "483104925608")
                KeyValueRowView(title: "Routing Number", value: "021000322")
                KeyValueRowView(title: "Bank Country", value: "United States")
                KeyValueRowView(title: "Bank Name", value: "Bank of America")
                KeyValueRowView(title: "Swift Code", value: "Swift Code")
            }
            
            infoNotes
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct DepositCashConfirmView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = DepositCashViewModel(api: MockApiManager())
        viewModel.selectedPaymentMethod = WithdrawalSettingItem(
            id: 1,
            paymentMethodId: 23,
            label: "PayPal Standard",
            img: "",
            email: "test123456@gmail.com",
            phone: nil,
            zelleId: nil,
            wiseTag: nil,
            accountName: nil,
            accountNumber: nil,
            bankName: nil,
            branchName: nil,
            branchCity: nil,
            billingAddress: nil,
            swiftCode: nil,
            country: nil
        )
        viewModel.selectedCurrency = viewModel.availableCurrencies.first
        return DepositCashConfirmView(viewModel: viewModel)
            .environmentObject(Router())
    }
}

