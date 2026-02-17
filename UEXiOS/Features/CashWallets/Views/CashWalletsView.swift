//
//  CashWalletsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct CashWalletsView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: CashWalletsViewModel
    @ObservedObject private var accountFlowViewModel: AccountFlowViewModel
    
    init(viewModel: CashWalletsViewModel, accountFlowViewModel: AccountFlowViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.accountFlowViewModel = accountFlowViewModel
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            header
            
            ScrollView {
                VStack(spacing: 12) {
                    headerBalanceSection
                        .padding(.horizontal, 23)
                    
                    actionButtons
                        .padding(.horizontal, 23)
                    
                    filterSelector
                    
                    UexSearchBar(searchText: $viewModel.searchText)
                        .padding(.horizontal, 23)
                    
                    Group {
                        if viewModel.loadingState == .loading {
                            TwoCircleSpinner(
                                size: 48,
                                lineWidth: 8,
                                bgColor: Color.gray.opacity(0.3),
                                highlightColor: Color.blue
                            )
                                .padding(.top, 40)
                        } else if viewModel.filteredBalances.isEmpty {
                            Text("No currencies found")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.tertiaryText)
                                .padding(.top, 40)
                        } else {
                            ForEach(viewModel.filteredBalances, id: \.id) { balance in
                                walletRow(balance)
                                    .opacity(viewModel.appearedWalletIds.contains(balance.id) ? 1.0 : 0.0)
                                    .offset(y: viewModel.appearedWalletIds.contains(balance.id) ? 0.0 : 20.0)
                                    .onAppear {
                                        viewModel.recordWalletAppearance(balanceId: balance.id)
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 23)
                }
                .padding(.bottom, TabBarView.height + 20)
            }
            .refreshable {
                await viewModel.load()
            }
        }
        .task {
            await viewModel.load()
        }
        .fullScreenCover(isPresented: $viewModel.showFundsOnHold) {
            FundsOnHoldView(
                viewModel: FundsOnHoldViewModel(api: viewModel.api),
                isPresented: $viewModel.showFundsOnHold
            )
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden(true)
    }
    
    private var header: some View {
        HStack {
            Spacer()
            
            Text("Cash wallets")
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            
            Spacer()
        }
        .padding(.horizontal, 23)
    }
    
    private var headerBalanceSection: some View {
        VStack(alignment: .leading, spacing: viewModel.showExpandedChart ? 12 : 0) {
            TotalBalanceHeaderView(
                title: "Total Balance",
                amountText: viewModel.totalBalanceText,
                onHoldText: viewModel.onHoldText,
                chartContent: BalanceLineChartView(points: viewModel.balanceHistory)
                    .frame(width: 74, height: 37),
                isExpanded: viewModel.showExpandedChart,
                isBalanceHidden: viewModel.isBalanceHidden,
                onToggleBalance: {
                    viewModel.toggleBalanceVisibility()
                },
                onExpand: {
                    withAnimation(Animation.easeInOut) {
                        viewModel.toggleExpandedChart()
                    }
                },
                onHoldTap: {
                    viewModel.presentFundsOnHold()
                }
            )
            
            if viewModel.showExpandedChart {
                BalanceHistoryInlineView(
                    viewModel: viewModel,
                    onCollapse: {
                        withAnimation(.easeInOut) {
                            viewModel.collapseExpandedChart()
                        }
                    },
                    showsCollapseButton: true
                )
            }
        }
        .padding(.top, 15)
        .frame(height: viewModel.showExpandedChart ? nil : 115, alignment: .topLeading)
    }
    
    private var actionButtons: some View {
        HStack(spacing: 0) {
            Spacer()
            
            walletActionButton(title: "Deposit", icon: Image(.arrowLeftdownWhiteIc)) {
                if !accountFlowViewModel.isKycTier1Passed {
                    ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                    return
                }
                router.push(.depositWebView)
            }
            
            Spacer()
            
            walletActionButton(title: "Withdraw", icon: Image(.withdrawDashboardIc)) {
                if !accountFlowViewModel.isKycTier1Passed {
                    ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                    return
                }
                router.push(.withdrawCashStart(WithdrawCashViewModel(api: viewModel.api)))
            }
            
            Spacer()
            walletActionButton(title: "Receive", icon: Image(.depositDashboardIc)) {
                router.push(.receiveCryptoStep1(ReceiveCryptoViewModel(api: viewModel.api)))
            }
            
            Spacer()
            
            walletActionButton(title: "Exchange", icon: Image(.exchangeArrowsIc)) {
                router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api)))
            }
            
            Spacer()
        }
        .padding(.vertical, 10)
    }
    
    private var filterSelector: some View {
        CustomHorizontalSelector(
            options: CashWalletsFilter.allCases,
            selectedOption: viewModel.selectedFilter,
            baseLineHorizontalInset: 0,
            title: { $0.rawValue },
            onSelect: { filter in
                viewModel.selectedFilter = filter
            }
        )
        .padding(.top, 4)
    }
    
    private func walletActionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 45, height: 45)
                    
                    icon
                        .renderingMode(.template)
                        .foregroundStyle(.primaryText)
                        .padding(10)
                }
                
                Text(title)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
            }
        }
    }
    
    private func walletRow(_ balance: Balance) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Rectangle()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                    .foregroundStyle(Color.primaryGreenBorder)
                
                if let imageURL = balance.currency.logoUrl {
                    RemoteImageView(imageUrl: imageURL, currencyCode: balance.currency.code)
                        .frame(width: 30, height: 30)
                        .clipShape(Circle())
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(balance.currency.code)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                
                Text((balance.currency.name).capitalized)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack {
                    
                    if let holdText = viewModel.formattedHoldText(for: balance) {
                        HStack(spacing: 2) {
                            Image(.lockIc)
                            Text(holdText)
                                .customFont(font: .robotoRegular, size: .footnote)
                                .foregroundStyle(.tertiaryText)
                        }
                    }
                    
                    Text(viewModel.formattedBalanceText(for: balance))
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                }
                
                Text("$" + balance.balanceUsd.formattedDecimal(precision: 2, usesGroupingSeparator: true))
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.primaryGreenBorder, lineWidth: 1)
        )
    }
}

#Preview {
    let emptyUser = UserResponse(
        id: nil,
        email: nil,
        firstName: nil,
        lastName: nil,
        fullName: nil,
        phone: nil,
        isAddressVerified: false,
        isIdentityVerified: false,
        isSubVerified: false,
        profile: UserProfile(),
        verification: nil,
        picture: nil,
        pictureThumb: nil,
        type: nil,
        applicantId: nil,
        totalVolumes: nil,
        nameMismatchAttempts: nil
    )
    return CashWalletsView(
        viewModel: CashWalletsViewModel(api: MockApiManager()),
        accountFlowViewModel: AccountFlowViewModel(user: emptyUser, api: MockApiManager())
    )
}
