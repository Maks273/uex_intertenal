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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("Transaction\nDetails".uppercased())
                    .customFont(font: .robotoBold, size: .titleXL)
                    .foregroundStyle(.primaryText)
                    .kerning(1.25)
                
                Spacer()
                
                Button {
                    isPresented = false
                } label: {
                    Image(.closeIc)
                }
            }
            .padding(.bottom, 15)
            
            PaddedScrollView(verticalPadding: 0, horizontalPadding: 0) {
                VStack(spacing: 10) {
                    VStack(alignment: .center, spacing: 20) {
                        HStack(alignment: .center, spacing: 15) {
                            Image(viewModel.transactionDetails?.currency.logo ?? "")
                                .resizable()
                                .frame(width: 60, height: 60, alignment: .center)
                                .padding(.all, 3)
                                .background(.primaryGreen.opacity(0.1))
                                .clipShape(Circle())
                                .padding(.trailing, -9)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Transaction Amount")
                                    .customFont(font: .robotoBold, size: .body)
                                
                                Text((viewModel.transactionDetails?.currency.code ?? "") + " " + (viewModel.transactionDetails?.total ?? ""))
                                    .customFont(font: .robotoBold, size: .body)
                                
                                Text(viewModel.transactionDetails?.updatedAt ?? "")
                                    .customFont()
                            }
                            .foregroundStyle(.primaryText)

                            Spacer()
                        }
                        
                        Button {
                            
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
                            Text("\(viewModel.transactionDetails?.id ?? 0)")
                            
                            Text("\(viewModel.transactionDetails?.transactionType.name ?? "")")
                            
                            Text("\(viewModel.transactionDetails?.paymentMethod.name ?? "")")
                            
                            Text("\(viewModel.transactionDetails?.totalFee ?? "")")
                                
                            Text("\(viewModel.transactionDetails?.currency.code ?? "")")
                            
                            Text("\(viewModel.transactionDetails?.status ?? "")")
                                .foregroundStyle(viewModel.transactionDetails?.statusColor ?? .primaryText)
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
                            Text((viewModel.transactionDetails?.currency.code ?? "") + " " + (viewModel.transactionDetails?.amount ?? ""))
                                .customFont()
                            
                            Text((viewModel.transactionDetails?.currency.code ?? "") + " " + (viewModel.transactionDetails?.total ?? ""))
                                .customFont()
                        }
                        .foregroundStyle(.primaryText)
                        
                        Spacer()
                    }
                    .padding(.vertical, 15)
                    .padding(.horizontal, 20)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                }
            }
        }
        .padding(.vertical, 35)
        .padding(.horizontal, 25)
        .background(.primaryBackground)
        
    }
}
