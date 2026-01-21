//
//  BalanceHistoryInlineView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

@MainActor
protocol BalanceHistoryProviding: ObservableObject {
    var historyChangePercentText: String { get }
    var historyChangePercentValue: Decimal { get }
    var historyChangeAmountText: String { get }
    var historyChangeIsPositive: Bool { get }
    var balanceHistory: [BalanceChartPoint] { get }
    var selectedHistoryInterval: BalanceHistoryInterval { get }
    
    func handleBalanceHistoryAppear()
    func selectHistoryInterval(_ interval: BalanceHistoryInterval)
}

//MARK: BalanceHistoryInlineView
struct BalanceHistoryInlineView<ViewModel: BalanceHistoryProviding>: View {
    @ObservedObject var viewModel: ViewModel
    let onCollapse: () -> Void
    let showsCollapseButton: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                if viewModel.historyChangePercentValue != 0 {
                    Text(viewModel.historyChangePercentText)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(viewModel.historyChangeIsPositive ? .primaryGreen : .red)
                }
                Spacer()
                Text(viewModel.historyChangeAmountText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)

                if showsCollapseButton {
                    Button {
                        onCollapse()
                    } label: {
                        Image(.ensmall)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .foregroundStyle(.primaryText)
                }
            }

            BalanceLineChartView(points: viewModel.balanceHistory)
                .frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(height: 1)

            BalanceHistoryIntervalSelector(
                selectedInterval: viewModel.selectedHistoryInterval
            ) { interval in
                viewModel.selectHistoryInterval(interval)
            }
        }
        .onAppear {
            viewModel.handleBalanceHistoryAppear()
        }
    }
}
