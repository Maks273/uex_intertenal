//
//  ExchangeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.12.2025.
//

import SwiftUI

struct ExchangeView: View {
    @StateObject private var viewModel: ExchangeViewModel
    
    init(viewModel: ExchangeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text(viewModel.title)
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
                .padding(.top, 20)
            
            StepsView(currentStep: viewModel.currentStep, maxStep: viewModel.maxSteps)
            
            PaddedScrollView(isFixedHeight: true, verticalPadding: 0, horizontalPadding: 0) {
                VStack(alignment: .center, spacing: 10) {
                    switch viewModel.currentStep {
                    case 1:
                        CreateExchangeOrderView(viewModel: viewModel)
                    case 2:
                        ConfirmExchangeView
                    case 3:
                        ExchangeCompleteView
                    case 4:
                        WriteReviewView
                    default: EmptyView()
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 10)
            }
        }
    }

    var ConfirmExchangeView: some View {
        VStack(alignment: .leading, spacing: 30) {
            HStack(alignment: .bottom, spacing: 10) {
                VStack(alignment: .center, spacing: 5) {
                    Text("Exchanged Amount:")
                    
                    Text("\(viewModel.fromAmount)   USD")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                
                Image(.exchangeIc)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 24, height: 24, alignment: .center)
                    .foregroundStyle(.primaryGreen)
                    .padding(.bottom, 6)
                
                VStack(alignment: .center, spacing: 5) {
                    Text("Getting Amount:")
                    
                    Text("\(viewModel.toAmount)   ADA")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 10)
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
            }
            
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .center, spacing: 5) {
                    Text("Exchange rate")
                        .customFont(font: .robotoBold, size: .body)
                    
                    Spacer()
                    
                    Text("USD 1 = ADA 1.359827")
                        .customFont()
                }
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.primaryGreen.opacity(0.1))
                
                HStack(alignment: .center, spacing: 5) {
                    Text("Fee")
                        .customFont(font: .robotoBold, size: .body)
                    
                    Spacer()
                    
                    Text("USDT 0")
                        .customFont()
                }
                .padding(.bottom, 5)
                
                HStack(alignment: .center, spacing: 5) {
                    Text("Total")
                        
                    Spacer()
                    
                    Text("ADA 1.359827")
                }
                .padding(.all, 10)
                .foregroundStyle(.primaryBlue)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .foregroundStyle(.primaryText)
            .customFont(font: .robotoBold, size: .body)
            
            HStack(alignment: .center, spacing: 5) {
                Button {
                    
                } label: {
                    HStack(spacing: 10) {
                        Image(.backSmallIc)
                        
                        Text("BACK")
                    }
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 15)
                    .background(.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                }
                
                Spacer(minLength: 30)
                
                Button {
                    viewModel.completeExchange()
                } label: {
                    Text("Confirm & Exchange")
                        .buttonStyle(.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .background(Image(.background3Ic).resizable())
        .clipShape(RoundedRectangle(cornerRadius: 35))
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
    
    var ExchangeCompleteView: some View {
        VStack(alignment: .center, spacing: 10) {
            HStack(alignment: .center, spacing: 30) {
                Spacer()
                
                Image(.successIc)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("SUCCESSS!")
                        .customFont(font: .robotoBold, size: .title2)
                    
                    Text("Currency exchange has been completed successfully")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(.primaryText)
                
                Spacer()
            }
            .padding(.bottom, 10)
            
            HStack(alignment: .center, spacing: 15) {
                Spacer()

                Text("1 USD")
                
                Image(.exchangeIc)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20, alignment: .center)
                    .foregroundStyle(.primaryGreen)
                
                Text("ADA 1.359827")
                
                Spacer()
            }
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.primaryGreen)
            .padding(.vertical, 15)
            .background(Color.primaryGreen.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            
            Text("New ballance wallet  USD 22000")
                .frame(maxWidth: .infinity, alignment: .center)
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
//            HStack(alignment: .center, spacing: 5) {
//                Button {
//                    
//                } label: {
//                    Text("Exchange Again")
//                        .buttonStyle(.primary)
//                }
//                
//                Spacer()
//                
//                Button {
//                    
//                } label: {
//                    Text("Write a review")
//                        .frame(maxWidth: .infinity, alignment: .center)
//                    .customFont(font: .robotoBold, size: .headline)
//                    .foregroundStyle(.primaryText)
//                    .padding(.vertical, 12)
//                    .background(.primaryBlue)
//                    .clipShape(RoundedRectangle(cornerRadius: 50))
//                }
//            }
            Button {
                
            } label: {
                Text("Exchange Again")
                    .buttonStyle(.primary)
            }
            .padding(.top, 20)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .background(Image(.background3Ic).resizable())
        .clipShape(RoundedRectangle(cornerRadius: 35))
        .overlay {
            RoundedRectangle(cornerRadius: 35)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
    
    var WriteReviewView: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("Your feedback helps us improve and make UEX better for you.")
                .customFont(font: .robotoRegular, size: .headline)
                .foregroundStyle(.tertiaryText)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    ExchangeView(viewModel: ExchangeViewModel(api: MockApiManager()))
}

struct StepsView: View {
    let currentStep: Int
    let maxStep: Int
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            ForEach(1...maxStep, id: \.self) { step in
                Text(currentStep == step ? "STEP \(step)" : "\(step)")
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(currentStep == step ? .primaryBlue : .tertiaryText)
                    .padding(.vertical, 5)
                    .padding(.horizontal, currentStep == step ? 30 : 14)
                    .background(currentStep == step ? .white.opacity(0.1) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: currentStep == step ? 55 : 0))
                    .overlay {
                        Circle()
                            .inset(by: 0.5)
                            .stroke(.primaryGreen.opacity(0.1), lineWidth: currentStep == step ? 0 : 1)
                    }
            }
        }
        .padding(.all, 5)
        .background(Color.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 55))
        .overlay {
            RoundedRectangle(cornerRadius: 55)
                .inset(by: 0.5)
                .stroke(.primaryGreen.opacity(0.1), lineWidth: 1)
        }
    }
}
