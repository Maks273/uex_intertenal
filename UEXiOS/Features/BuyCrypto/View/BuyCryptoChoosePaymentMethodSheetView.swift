//
//  BuyCryptoChoosePaymentMethodSheetView.swift
//  UEXiOS
//

import SwiftUI

struct BuyCryptoChoosePaymentMethodSheetView: View {
    @ObservedObject var viewModel: BuyCryptoViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(viewModel.paymentMethodItems) { item in
                            paymentMethodRow(item: item)
                            Divider()
                                .background(Color.white.opacity(0.06))
                                .padding(.horizontal, 20)
                        }

                        payWithBalanceSectionHeader
                        payWithBalanceRow
                    }
                }
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(UnevenRoundedRectangle(cornerRadii: .init(topLeading: 23, bottomLeading: 0, bottomTrailing: 0, topTrailing: 23)))
            .ignoresSafeArea(edges: .bottom)
        }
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
            HStack {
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
                Spacer()
                Text(item.feeText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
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
        } label: {
            HStack(spacing: 12) {
                Image(.cardIc)
                    .font(.system(size: 24))
                    .foregroundStyle(.primaryText)
                VStack(alignment: .leading, spacing: 4) {
                    Text("USD Balance")
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                    if viewModel.hasUsdBalance {
                        Text(viewModel.usdBalanceDisplayText)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.tertiaryText)
                    } else {
                        HStack(spacing: 8) {
                            Text(viewModel.usdBalanceDisplayText)
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.tertiaryText)
                            Spacer(minLength: 0)
                            
                            Text("Deposit funds")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryBlue)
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
        .disabled(!viewModel.hasUsdBalance)
    }
}

// MARK: - Preview

#Preview("Sheet – zero balance") {
    let vm = BuyCryptoViewModel()
    vm.usdBalanceAmount = 0
    return BuyCryptoChoosePaymentMethodSheetView(viewModel: vm)
}

#Preview("Sheet – with balance") {
    let vm = BuyCryptoViewModel()
    vm.usdBalanceAmount = 1000
    return BuyCryptoChoosePaymentMethodSheetView(viewModel: vm)
}
