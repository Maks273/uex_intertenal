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
        HStack(alignment: .center) {
            Text("Choose payment method")
                .customFont(font: .robotoBold, size: .title3)
                .foregroundStyle(.primaryText)

            Spacer()

            Text("Fee (est.)")
                .customFont(font: .robotoRegular, size: .caption1)
                .foregroundStyle(.tertiaryText)

            Button {
                viewModel.closePaymentMethodSheet()
            } label: {
                Image(.closeIc)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFill()
                    .foregroundStyle(.primaryGrayIcons)
                    .frame(width: 16, height: 16)
                    .padding(12.5)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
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

    private var payWithBalanceRow: some View {
        Button {
            viewModel.selectPayWithBalance()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "creditcard")
                    .font(.system(size: 24))
                    .foregroundStyle(.primaryText)
                VStack(alignment: .leading, spacing: 4) {
                    Text("USD Balance")
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    if viewModel.hasUsdBalance {
                        Text(viewModel.usdBalanceDisplayText)
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.tertiaryText)
                    } else {
                        Text("Deposit funds")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.primaryBlue)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(viewModel.payWithBalanceSelected ? Color.white.opacity(0.1) : Color.clear)
            .contentShape(Rectangle())
            .opacity(viewModel.hasUsdBalance ? 1 : 0.7)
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
