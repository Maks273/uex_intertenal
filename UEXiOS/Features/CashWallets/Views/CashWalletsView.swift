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
                                    .onTapGesture {
                                        router.push(.cryptoWalletDetail(CryptoWalletDetailViewModel(balance: balance, api: viewModel.api)))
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
            
            Text("Cash Wallets")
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
    
    private static let actionButtonBlue = Color(hex: "2563EB")
    private static let actionButtonGray = Color.white.opacity(0.2)
    private static let actionButtonCornerRadius: CGFloat = 16
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                primaryActionButton(title: "Deposit Cash", icon: Image(.arrowLeftdownWhiteIc)) {
                    if !accountFlowViewModel.isKycTier1Passed {
                        ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                        return
                    }
                    router.push(.depositCashStart(DepositCashViewModel(api: viewModel.api, userEmail: accountFlowViewModel.user.email)))
                }
                secondaryActionButton(title: "Withdraw Cash", icon: Image(.withdrawDashboardIc)) {
                    if !accountFlowViewModel.isKycTier1Passed {
                        ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                        return
                    }
                    router.push(.withdrawCashStart(WithdrawCashViewModel(api: viewModel.api, userEmail: accountFlowViewModel.user.email)))
                }
            }
            HStack(spacing: 5) {
                tertiaryActionButton(title: "Send Crypto", icon: Image(.sendCryptoIc)) {
                    if !accountFlowViewModel.isKycTier1Passed {
                        ToastManager.shared.show(type: .warning, message: "KYC verification is required. Please complete verification in Account.")
                        return
                    }
                    router.push(.sendCryptoSelectCrypto(SendCryptoViewModel(api: viewModel.api)))
                }
                tertiaryActionButton(title: "Receive Crypto", icon: Image(.receiveCryptoIc)) {
                    router.push(.receiveCryptoStep1(ReceiveCryptoViewModel(api: viewModel.api)))
                }
                
                tertiaryActionButton(title: "Buy", icon: Image(.cartIc)) {
                    let buyVm = BuyCryptoViewModel()
                    buyVm.api = viewModel.api
                    router.push(.buyCrypto(buyVm))
                }
                
                tertiaryActionButton(title: "Exchange", icon: Image(.exchangeIc)) {
                    router.push(.exchangeCreate(ExchangeViewModel(api: viewModel.api)))
                }
            }
        }
        .padding(.vertical, 10)
    }
    
    private func primaryActionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                icon.renderingMode(.template).foregroundStyle(.white)
                Text(title)
                    .customFont(font: .robotoBold, size: .footnote)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Self.actionButtonBlue)
            .clipShape(RoundedRectangle(cornerRadius: Self.actionButtonCornerRadius))
        }
    }
    
    private func secondaryActionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                icon
                    .renderingMode(.template)
                    .foregroundStyle(.white)
                Text(title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Self.actionButtonGray)
            .clipShape(RoundedRectangle(cornerRadius: Self.actionButtonCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Self.actionButtonCornerRadius)
                    .stroke(Self.actionButtonBlue, lineWidth: 1)
            )
        }
    }
    
    private func tertiaryActionButton(title: String, icon: Image, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                icon
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.white)
                    .frame(width: 25, height: 25)
                
                Text(title)
                    .customFont(font: .robotoBold, size: .footnote)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 57)
            .padding(.vertical, 10)
            .padding(.horizontal, 8)
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: Self.actionButtonCornerRadius))
        }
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
