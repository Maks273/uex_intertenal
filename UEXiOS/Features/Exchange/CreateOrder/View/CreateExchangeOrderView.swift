//
//  CreateExchangeOrderView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct CreateExchangeOrderView: View {
    @StateObject private var viewModel: CreateExchangeOrderViewModel
    
    init(viewModel: CreateExchangeOrderViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 3) {
            HStack {
                Spacer()
                
                Text("FROM")
            }
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.primaryText)
            .padding(.trailing, 10)
            
            HStack(alignment: .center, spacing: 5) {
                Button {
                    
                } label: {
                    HStack(alignment: .center, spacing: 25) {
                        Text("USD")
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                        
                        Image(.dropdownDownArrowIc)
                    }
                    .padding(.vertical, 7.5)
                    .padding(.horizontal, 10)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                }
                
                Spacer()
                
                TextField("", text: $viewModel.fromAmount)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(.primaryText)
                    .placeholder(when: viewModel.fromAmount.isEmpty) {
                        Text("0")
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .foregroundStyle(.tertiaryText)
                    }
            }
            .customFont(font: .robotoBold, size: .headline)
            .padding(.vertical, 10)
            .padding(.leading, 10)
            .padding(.trailing, 25)
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .inset(by: 0.5)
                    .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
            }
            
            HStack(alignment: .center, spacing: 5) {
                Text("Balance 100.0")
                    .customFont()
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Group {
                    Button {
                        
                    } label: {
                        Text("10%")
                    }
                    
                    Button {
                        
                    } label: {
                        Text("50%")
                    }
                    
                    Button {
                        
                    } label: {
                        Text("80%")
                    }
                    
                    Button {
                        
                    } label: {
                        Text("MAX")
                    }
                }
                .customFont(font: .robotoMedium, size: .footnote)
                .foregroundStyle(.tertiaryText)
            }
            .padding(.horizontal, 10)
            
            Image(.exchangeArrowsIc)
                .padding(.all, 10)
                .background(.white.opacity(0.1))
                .clipShape(Circle())
            
            HStack {
                Spacer()
                
                Text("TO")
            }
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.primaryText)
            .padding(.trailing, 10)
            
            HStack(alignment: .center, spacing: 5) {
                Button {
                    
                } label: {
                    HStack(alignment: .center, spacing: 25) {
                        Text("BTC")
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                        
                        Image(.dropdownDownArrowIc)
                    }
                    .padding(.vertical, 7.5)
                    .padding(.horizontal, 10)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                }
                
                Spacer()
                
                TextField("", text: $viewModel.fromAmount)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(.primaryText)
                    .placeholder(when: viewModel.fromAmount.isEmpty) {
                        Text("0")
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .foregroundStyle(.tertiaryText)
                    }
            }
            .customFont(font: .robotoBold, size: .headline)
            .padding(.vertical, 10)
            .padding(.leading, 10)
            .padding(.trailing, 25)
            .overlay {
                RoundedRectangle(cornerRadius: 15)
                    .inset(by: 0.5)
                    .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
            }
            
            Text("Balance 100.0")
                .frame(maxWidth: .infinity, alignment: .leading)
                .customFont()
                .foregroundStyle(.primaryText)
                .padding(.horizontal, 10)
            
            Text("Exchange rate 1 BTC = 88233.87 USD")
                .frame(maxWidth: .infinity, alignment: .center)
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.primaryText)
                .lineLimit(1)
                .padding(.vertical, 10)
                .background(.primaryGreen.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.top, 2)
            
            Button {
//                viewModel.reviewOrder()
            } label: {
                HStack(spacing: 10) {
                    Text("Review order")
                    
                    Image(.arrowForwardIc)
                        .renderingMode(.template)
                        .foregroundStyle(.primaryButtonText)
                }
                .buttonStyle(.primary)
            }
            .padding(.top, 15)
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 15)
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0, green: 1, blue: 0.68), location: 0.00),
                    Gradient.Stop(color: Color(red: 0, green: 0.22, blue: 0.47), location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
            .opacity(0.1)
        )
        .cornerRadius(35)
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
}
