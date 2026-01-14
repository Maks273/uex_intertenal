//
//  TransactionDetailsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct TransactionDetailsView: View {
    @StateObject private var viewModel: TransactionDetailsViewModel
    @Binding var isPresented: Bool
    
    init(viewModel: TransactionDetailsViewModel, isPresented: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _isPresented = isPresented
    }
    
    private var transactionDetails: TransactionDetails? {
        viewModel.transactionDetails
    }
    
    private var currencyCode: String {
        transactionDetails?.currency.code ?? viewModel.transaction.currency.code
    }
    
    private var amount: String {
        transactionDetails?.amount ?? viewModel.transaction.amount
    }
    
    private var total: String {
        transactionDetails?.total ?? viewModel.transaction.total
    }
    
    private var currencyLogoUrl: URL? {
        transactionDetails?.currency.logoUrl ?? viewModel.transaction.currency.logoUrl
    }
    
    private var currency: Currency {
        transactionDetails?.currency ?? viewModel.transaction.currency
    }
    
    private var exchangedAmountText: String {
        "\(currencyCode) \(amount.formattedDecimal())"
    }
    
    private var totalAmountText: String {
        let totalValue = total
        let sign = totalValue.hasPrefix("-") ? "-" : "+"
        let absoluteValue = totalValue.hasPrefix("-") ? String(totalValue.dropFirst()) : totalValue
        return "\(currencyCode) \(sign)\(absoluteValue.formattedDecimal())"
    }
    
    private var transactionTypeLabel: String {
        transactionDetails?.transactionType.label ?? viewModel.transaction.transactionType.label
    }
    
    private var totalFeeText: String {
        let fee = transactionDetails?.totalFee ?? viewModel.transaction.totalFee ?? "0"
        let feeDouble = Double(fee) ?? 0.0
        if feeDouble == 0.0 {
            return "-"
        }
        return "\(currencyCode) \(fee.formattedDecimal())"
    }
    
    var body: some View {
        ZStack {
            // Blur background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    isPresented = false
                }
            
            // Centered content
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("TRANSACTION\nDETAILS")
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                        .kerning(1.25)
                    
                    Spacer()
                    
                    Button {
                        isPresented = false
                    } label: {
                        Image(.closeIc)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#00408A").opacity(0.15))
                
                // White line under header
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 1)
                
                PaddedScrollView(verticalPadding: 12, horizontalPadding: 12) {
                VStack(spacing: 10) {
                    VStack(alignment: .center, spacing: 20) {
                        HStack(alignment: .center, spacing: 15) {
                            RemoteImageView(imageUrl: currencyLogoUrl, currencyCode: currency.code)
                                .frame(width: 60, height: 60, alignment: .center)
                                .aspectRatio(contentMode: .fit)
                                .padding(.all, 3)
                                .background(.primaryGreen.opacity(0.1))
                                .clipShape(Circle())
                                .padding(.trailing, -9)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Exchanged Amount")
                                    .customFont(font: .robotoBold, size: .body)
                                
                                Text(exchangedAmountText)
                                    .customFont(font: .robotoBold, size: .body)
                                
                                Text(transactionDetails?.formattedDate ?? "")
                                    .customFont()
                            }
                            .foregroundStyle(.primaryText)

                            Spacer()
                        }
                        
                        Button {
                            Task {
                                await viewModel.downloadPDF()
                            }
                        } label: {
                            Text("PDF")
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.primaryBlue)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 50)
                                .clipShape(RoundedRectangle(cornerRadius: 35))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 35)
                                        .stroke(Color.primaryBlue, lineWidth: 1)
                                }
                        }
                    }
                    .padding(.all, 20)
                    .background(
                        LinearGradient(
                            stops: [
                                Gradient.Stop(color: Color(red: 0, green: 1, blue: 0.68), location: 0.00),
                                Gradient.Stop(color: Color(red: 0, green: 0.4, blue: 0.87), location: 1.00),
                            ],
                            startPoint: UnitPoint(x: 0, y: 0.5),
                            endPoint: UnitPoint(x: 1, y: 0.5)
                        )
                        .opacity(0.1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    
                    HStack(alignment: .center, spacing: 27) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Transaction ID")
                            
                            Text("Transaction Type")
                            
                            Text("Payment Method")
                            
                            Text("Transaction Fee")
                            
                            Text("Currency")
                            
                            Text("Status")
                        }
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text(transactionDetails?.uuid ?? viewModel.transaction.uuid)
                            
                            Text(transactionTypeLabel)
                            
                            Text(transactionDetails?.paymentMethod.name ?? viewModel.transaction.paymentMethod.name)
                            
                            Text(totalFeeText)
                                
                            Text(currencyCode)
                            
                            Text(transactionDetails?.status ?? viewModel.transaction.status)
                                .foregroundStyle(transactionDetails?.statusColor ?? viewModel.transaction.statusColor)
                        }
                        .customFont()
                        .foregroundStyle(.primaryText)
                        
                        Spacer()
                    }
                    .padding(.vertical, 15)
                    .padding(.horizontal, 20)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .overlay {
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color.primaryGreen.opacity(0.1), lineWidth: 1)
                    }
                    
                    HStack(alignment: .center, spacing: 10) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Exchanged Amount")
                                .customFont(font: .robotoBold, size: .body)
                            
                            Text("Total Amount")
                                .customFont(font: .robotoBold, size: .body)
                        }
                        .foregroundStyle(.primaryText)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text(exchangedAmountText)
                                .customFont()
                            
                            Text(totalAmountText)
                                .customFont()
                        }
                        .foregroundStyle(.primaryText)
                        
                        Spacer()
                    }
                    .padding(.vertical, 15)
                    .padding(.horizontal, 20)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    
                    // Withdrawal Account section if detail exists
                    if let detail = transactionDetails?.detail.detail, !detail.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Withdrawal Account")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                            
                            HStack {
                                Text(detail)
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.primaryText)
                                
                                Spacer()
                                
                                Button {
                                    UIPasteboard.general.string = detail
                                } label: {
                                    Image(.copyIc)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                }
                            }
                        }
                        .padding(.vertical, 15)
                        .padding(.horizontal, 20)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                }
                }
            }
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .task {
                await viewModel.loadTransactionDetails()
            }
            .alert("PDF Downloaded", isPresented: $viewModel.showPDFSuccessAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.pdfSuccessMessage)
            }
            .alert("Error", isPresented: $viewModel.showPDFErrorAlert) {
                Button("OK", role: .cancel) { }
                if viewModel.pdfWebURL != nil {
                    Button("Open in Browser") {
                        viewModel.openPDFInBrowser()
                    }
                }
            } message: {
                Text(viewModel.pdfErrorMessage ?? "Failed to download PDF. Please try again.")
            }
            .alert("PDF Not Available", isPresented: $viewModel.showPDFOpenInBrowserAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Open in Browser") {
                    viewModel.openPDFInBrowser()
                }
            } message: {
                Text("PDF is not available for download. Would you like to open it in your browser instead?")
            }
        }
    }
}
