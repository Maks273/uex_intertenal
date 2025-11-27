//
//  SecurityVerificationView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 24.11.2025.
//

import SwiftUI

struct SecurityVerificationView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SecurityVerificationViewModel
    private let boxAmount: Int = 6
    
    init(viewModel: SecurityVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 30) {
                Button {
                    router.pop()
                } label: {
                    Image(.backIc)
                        .padding(.leading, 23)
                }
                
                PaddedScrollView(verticalPadding: 0) {
                    VStack(alignment: .leading, spacing: 30) {
                        Text("SECURITY VERIFICATION")
                            .customFont(font: .robotoBold, size: .titleXL)
                            .foregroundStyle(.primaryText)
                            .kerning(1.25)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Use the code from the")
                            
                            HStack(alignment: .center, spacing: 8) {
                                Image(.googleAuthIc)
                                
                                Text("Google Authenticator app:")
                            }
                            
                        }
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        
                        HStack(spacing: 12) {
                            ForEach(0..<6, id: \.self) { index in
                                VerficationTextField(text: $viewModel.codes[index], isFirstResponder: viewModel.isFirstResponders[index],
                                                     onChanged: { value in
                                    viewModel.changeFirstResponder(index + 1)
                                },
                                                     onDelete: {
                                    viewModel.changeFirstResponder(index - 1)
                                })
                                .frame(width: max(0, CGFloat(geometry.size.width / 6) - 19), height: max(0, CGFloat(geometry.size.width / 6) - 19))
                            }
                        }
                        
                        HStack(alignment: .center, spacing: 15) {
                            Image(.checkBoxIc)
                            
                            Text("Remember me in this device for 1 week")
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.primaryText)
                        }
                        
                        Button {
                            
                        } label: {
                            Text("Continue")
                                .buttonStyle(.primary)
                        }
                    }
                }
            }
            .gradientBackground()
        }
    }
}

#Preview {
    SecurityVerificationView(viewModel: SecurityVerificationViewModel())
}
