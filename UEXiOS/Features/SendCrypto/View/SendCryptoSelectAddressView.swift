//
//  SendCryptoSelectAddressView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct SendCryptoSelectAddressView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: SendCryptoViewModel
    
    init(viewModel: SendCryptoViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()
            
            VStack(alignment: .center, spacing: 16) {
                UexNavigationView(title: "Select Address") {
                    router.pop()
                }
                .padding(.horizontal, 23)
                .padding(.top, 20)
                
                PaddedScrollView(verticalPadding: 0, horizontalPadding: 23) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Text("Whitelist")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                            
                            Spacer()
                            
                            Button {
                                // TODO: wire manage whitelist
                            } label: {
                                HStack(spacing: 4) {
                                    Text("Manage")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.primaryText)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.primaryText)
                                }
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        
                        UexSearchBar(searchText: $viewModel.searchText)
                        
                        if viewModel.filteredAddresses.isEmpty {
                            VStack(spacing: 6) {
                                Text("No saved addresses yet")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)
                                
                                Text("Add trusted wallets to send crypto faster and reduce mistakes.")
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.tertiaryText)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            VStack(alignment: .leading, spacing: 12) {
                            ForEach(viewModel.filteredAddresses) { address in
                                Button {
                                    viewModel.selectedAddress = address
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(address.address)
                                            .customFont(font: .robotoRegular, size: .body)
                                            .foregroundStyle(.primaryText)
                                            .lineLimit(2)
                                        
                                        Text(address.network)
                                            .customFont(font: .robotoRegular, size: .footnote)
                                            .foregroundStyle(.tertiaryText)
                                    }
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.white.opacity(0.05))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                            }
                        }
                        
                        Button {
                            // TODO: wire add address
                        } label: {
                            Text("+ Add address")
                                .customFont(font: .robotoBold, size: .body)
                                .foregroundStyle(.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                        .padding(.top, 10)
                    }
                    .padding(.top, 6)
                }
            }
            .background(.primaryBackground)
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarBackButtonHidden()
        .onChange(of: viewModel.selectedAddress?.id) { _ in
            guard viewModel.selectedAddress != nil else { return }
            router.pop()
        }
    }
}


#Preview {
    SendCryptoSelectAddressView(viewModel: SendCryptoViewModel(api: MockApiManager()))
        .environmentObject(Router())
}
