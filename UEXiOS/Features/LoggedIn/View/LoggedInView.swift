//
//  LoggedInView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct LoggedInView: View {
    @StateObject private var viewModel: LoggedInViewModel
    @State private var presentSideMenu: Bool = false
    
    init(viewModel: LoggedInViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 5) {
                Button {
                    presentSideMenu.toggle()
                } label: {
                    Image(presentSideMenu ? .closeIc : .menuIc)
                }
                
                Image(.logoIc)
                    .resizable()
                    .frame(width: 84, height: 30)
                
                Spacer()
                
                Button {
                    
                } label: {
                    Image(.bellIc)
                        .padding(.all, 7.5)
                        .background(.white.opacity(0.1))
                        .clipShape(Circle())
                        .overlay(alignment: .topTrailing) {
                            if viewModel.notificationsCount > 0 {
                                Text("\(viewModel.notificationsCount)")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)
                                    .padding(.horizontal, 6)
                                    .background(Color.primaryBlue)
                                    .clipShape(Circle())
                            }
                        }
                }
            }
            .padding(.horizontal, 25)
            .padding(.bottom, 17)
            .background(Color(hex: "#00408A").opacity(0.15))
            
            ZStack {
                Group {
                    switch viewModel.currentScreen {
                    case .dashboard:
                        DashboardView(viewModel: DashboardViewModel(api: viewModel.api))
                    case .transactions:
                        TransactionsView(viewModel: TransactionsViewModel(api: viewModel.api))
                    case .sendCrypto:
                        EmptyView()
                    case .receiveCrypto:
                        ReceiveCryptoView(viewModel: ReceiveCryptoViewModel(api: viewModel.api))
                    case .exchange:
                        ExchangeView(viewModel: ExchangeViewModel(api: viewModel.api))
                    case .logout:
                        EmptyView()
                    }
                }
                .padding(.top, 15)
                
                SideMenu(isShowing: $presentSideMenu, content: AnyView(SideMenuView(presentSideMenu: $presentSideMenu, currentItem: $viewModel.currentScreen)))
            }
        }
        .navigationBarBackButtonHidden()
        .gradientBackground()
    }
}
