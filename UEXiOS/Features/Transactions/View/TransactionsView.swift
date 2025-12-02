//
//  TransactionsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel: TransactionsViewModel
    
    init(viewModel: TransactionsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottom) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color(hex: "#42A8D1").opacity(0.15))
                
                VStack(alignment: .leading, spacing: 30) {
                    Text("History of transactions".uppercased())
                        .customFont(font: .robotoBold, size: .titleXL)
                        .foregroundStyle(.primaryText)
                        .kerning(1.25)
                    
                    HStack(spacing: 12) {
                        ForEach(TimelineTransactionInterval.allCases, id: \.self) { option in
                            Button {
                                withAnimation(.easeInOut) {
                                    viewModel.interval = option
                                }
                            } label: {
                                VStack(alignment: .center, spacing: 10) {
                                    Text(option.rawValue)
                                        .customFont(font: .robotoRegular, size: .headline)
                                        .foregroundColor(viewModel.interval == option ? .primaryBlue : .tertiaryText)
                                    
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(viewModel.interval == option ? .primaryBlue : .clear)
                                        .padding(.horizontal, 15)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 25)
            }
            
            HStack {
                Spacer()
                
                Button {
                    viewModel.toggleFilter()
                } label: {
                    HStack(alignment: .center, spacing: 10) {
                        Text("Filter")
                            .customFont(font: .robotoRegular, size: .headline)
                        
                        Image(viewModel.isFilterOpened ? .closeIc : .filterIc)
                            .renderingMode(.template)
                            .resizable()
                            .frame(width: 20, height: 20, alignment: .center)
                    }
                    .foregroundStyle(viewModel.isFilterOpened ? .primaryBlue : .primaryText)
                    .padding(.vertical, viewModel.isFilterOpened ? 7.5 : 0)
                    .padding(.horizontal, viewModel.isFilterOpened ? 20 : 0)
                    .background(viewModel.isFilterOpened ? .white.opacity(0.1) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 35))
                }
            }
            .padding(.trailing, 25)
            
            PaddedScrollView(verticalPadding: 0) {
                VStack {
                    if viewModel.transactions.isEmpty {
                        NoTransactionsView
                            .padding(.vertical, 58)
                    } else {
                        ForEach(viewModel.transactions) { transaction in
                            TransactionItemView(transaction) { tr in
                                viewModel.selectedTransaction = tr
                                viewModel.navigateToDetails = true
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 20)
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .inset(by: 0.5)
                        .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
                }
            }
        }
        .fullScreenCover(isPresented: $viewModel.navigateToDetails) {
            if let transaction = viewModel.selectedTransaction {
                TransactionDetailsView(viewModel: TransactionDetailsViewModel(api: viewModel.api, transaction: transaction), isPresented: $viewModel.navigateToDetails)
            }
        }
    }
    
    var NoTransactionsView: some View {
        VStack(alignment: .center, spacing: 10) {
            Image(.exchangeIc)
                .renderingMode(.template)
                .foregroundStyle(.primaryBlue)
                .padding(.all, 8)
                .background(Color(hex: "#00408A").opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.bottom, 5)
            
            Text("Your transactions will appear here")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundColor(.primaryText)
            
            Text("All your transactions will be displayed on this page as soon as you start making transactions")
                .customFont()
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
        }
    }
    
    func TransactionItemView(_ transaction: Transaction, onDetailsTap: @escaping (_ transaction: Transaction) -> Void) -> some View {
        HStack(alignment: .center, spacing: 14.5) {
            VStack(alignment: .leading, spacing: 5) {
                Text(transaction.transactionType.name)
                
                Text(transaction.updatedAt)
            }
            .customFont(font: .robotoRegular, size: .footnote)
            .foregroundStyle(.primaryText)
            
            Image(transaction.currency.logo)
                .resizable()
                .frame(width: 28, height: 28, alignment: .center)
                .padding(.all, 3)
                .background(.primaryGreen.opacity(0.1))
                .clipShape(Circle())
                .padding(.trailing, -9)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(transaction.displayPrice)
                    .foregroundStyle(.primaryText)
                
                
                Text(transaction.status)
                    .foregroundStyle(.primaryGreen)
            }
            .customFont(font: .robotoRegular, size: .footnote)
            
            Spacer()
            
            Button {
                onDetailsTap(transaction)
            } label: {
                Image(.arrowForwardIc)
                    .padding(.all, 3)
                    .background(.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .padding(.all, 10)
        .background(.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(api: MockApiManager()))
}
