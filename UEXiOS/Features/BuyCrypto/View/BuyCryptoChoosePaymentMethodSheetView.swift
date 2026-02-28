//
//  BuyCryptoChoosePaymentMethodSheetView.swift
//  UEXiOS
//

import SwiftUI

struct BuyCryptoChoosePaymentMethodSheetView: View {
    @EnvironmentObject private var router: Router
    @ObservedObject var viewModel: BuyCryptoViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .ignoresSafeArea(.all)

            VStack(spacing: 0) {
                header
                if viewModel.isPaymentMethodsLoading {
                    paymentMethodsLoadingView
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            if viewModel.paymentMethodItems.isEmpty {
                                emptyPaymentMethodsView
                            } else {
                                ForEach(viewModel.paymentMethodItems) { item in
                                    paymentMethodRow(item: item)
                                    Divider()
                                        .background(Color.white.opacity(0.06))
                                        .padding(.horizontal, 20)
                                }
                            }

                            payWithBalanceSectionHeader
                            payWithBalanceRow
                        }
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(UnevenRoundedRectangle(cornerRadii: .init(topLeading: 23, bottomLeading: 0, bottomTrailing: 0, topTrailing: 23)))
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
            .padding(.top, 70)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            Task { await viewModel.loadEstimatedFeesForPaymentMethods() }
        }
    }

    private var paymentMethodsLoadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .primaryText))
                .scaleEffect(1.2)
            Text("Loading payment methods...")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.tertiaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private var emptyPaymentMethodsView: some View {
        Text("No payment methods available")
            .customFont(font: .robotoRegular, size: .body)
            .foregroundStyle(.tertiaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
    }

    private var header: some View {
        SheetHeaderView(
            title: "Choose payment method",
            onClose: { viewModel.closePaymentMethodSheet() },
            bottomTrailingText: "Fee (est.)"
        )
    }

    private func paymentMethodRow(item: BuyCryptoPaymentMethodItem) -> some View {
        Button {
            viewModel.selectPaymentMethod(item)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    if let subtitle = item.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.tertiaryText)
                    }
                }
                Spacer(minLength: 8)
                Text(viewModel.feeTextForPaymentMethod(item))
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(viewModel.selectedPaymentMethod == item && !viewModel.payWithBalanceSelected ? Color.white.opacity(0.1) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var payWithBalanceSectionHeader: some View {
        Text("Pay with balance")
            .customFont(font: .robotoBold, size: .body)
            .foregroundStyle(.tertiaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)
    }

    private var payWithBalanceRow: some View {
        Button {
            viewModel.selectPayWithBalance()
            viewModel.closePaymentMethodSheet()
        } label: {
            HStack(spacing: 12) {
                Image(.cardIc)
                    .font(.system(size: 24))
                    .foregroundStyle(.primaryText)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(viewModel.selectedPayCurrency?.code ?? "USD") Balance")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.secondaryText)
                    if viewModel.hasBalanceForSelectedPayCurrency {
                        Text(viewModel.balanceForSelectedPayCurrencyDisplayText)
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                    } else {
                        HStack(spacing: 8) {
                            Text(viewModel.balanceForSelectedPayCurrencyDisplayText)
                                .customFont(font: .robotoBold, size: .headline)
                                .foregroundStyle(.tertiaryText)
                            Spacer(minLength: 0)
                            
                            Button {
                                viewModel.closePaymentMethodSheet()
                                if let api = viewModel.api {
                                    router.push(.depositCashStart(DepositCashViewModel(api: api, preselectedCurrencyCode: viewModel.selectedPayCurrency?.code)))
                                }
                            } label: {
                                Text("Deposit funds")
                                    .customFont(font: .robotoBold, size: .headline)
                                    .foregroundStyle(.primaryLightBlue)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(viewModel.payWithBalanceSelected ? Color.white.opacity(0.1) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Sheet – zero balance") {
    let vm = BuyCryptoViewModel()
    vm.usdBalanceAmount = 0
    return BuyCryptoChoosePaymentMethodSheetView(viewModel: vm)
        .environmentObject(Router())
}

#Preview("Sheet – with balance") {
    let vm = BuyCryptoViewModel()
    vm.usdBalanceAmount = 1000
    return BuyCryptoChoosePaymentMethodSheetView(viewModel: vm)
        .environmentObject(Router())
}
