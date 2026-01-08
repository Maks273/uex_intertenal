//
//  SideMenuView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 01.12.2025.
//

import SwiftUI

struct SideMenuView: View {
    @Binding var presentSideMenu: Bool
    @Binding var currentItem: SideMenuRowType
    let viewModel: LoggedInViewModel
    @State private var showLogoutAlert: Bool = false
    
    init(presentSideMenu: Binding<Bool>, currentItem: Binding<SideMenuRowType>, viewModel: LoggedInViewModel) {
        _presentSideMenu = presentSideMenu
        _currentItem = currentItem
        self.viewModel = viewModel
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(alignment: .leading) {
                ForEach(SideMenuRowType.allCases, id: \.self) { row in
                    RowView(row: row) {
                        switch row {
                        case .dashboard:
                            currentItem = .dashboard
                        case .transactions:
                            currentItem = .transactions
                        case .sendCrypto:
                            currentItem = .sendCrypto
                        case .receiveCrypto:
                            currentItem = .receiveCrypto
                        case .exchange:
                            currentItem = .exchange
                        case .logout:
                            guard !viewModel.isLoggingOut else { return }
                            showLogoutAlert = true
                            return
                        }
                        presentSideMenu = false
                    }
                }
                
                Spacer()
            }
            .padding(.top, 20)
            .transaction { transaction in
                transaction.disablesAnimations = true
            }
            .alert("Logout", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Logout", role: .destructive) {
                    Task {
                        await viewModel.logout()
                    }
                }
            } message: {
                Text("Are you sure you want to logout?")
            }
        }
    }
    
    func RowView(row: SideMenuRowType, hideDivider: Bool = false, action: @escaping (() -> Void)) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 8) {
                row.icon
                    .renderingMode(.template)
                
                Text(row.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .customFont(font: .robotoRegular, size: .headline)
                    .padding(.vertical, 15)
            }
            .foregroundStyle(row == currentItem ? .primaryBlue  : .tertiaryText)
            .padding(.vertical, 10)
            .padding(.horizontal, 15)
            .background(row == currentItem ? Color(hex: "#00408A").opacity(0.15) : .clear)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 20)
        }
    }
}
