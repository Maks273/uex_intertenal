//
//  DepositSelectCurrencyView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

enum DepositSelectContentMode {
    case currency
    case transferType
}

struct DepositSelectCurrencyView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: DepositCashViewModel
    var mode: DepositSelectContentMode = .currency
    @State private var localTransferTypes: [String] = []

    var body: some View {
        Group {
            if mode == .transferType {
                transferTypeListView
            } else {
                CurrencyPickerPopoverView(
                    currencies: displayItems,
                    selectedCurrency: selectedDisplayItem,
                    onSelect: onSelectItem,
                    onDismiss: { DispatchQueue.main.async { router.pop() } },
                    title: "Select Currency",
                    searchPlaceholder: "Search",
                    showsIcon: false,
                    showsHeaderTitle: false,
                    emptyStateMessage: "No currencies found"
                )
                .id("currency-\(viewModel.availableCurrencies.count)")
            }
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .task(id: mode) {
            if mode == .transferType {
                await viewModel.loadWireTransferTypes()
                await MainActor.run {
                    localTransferTypes = viewModel.wireTransferTypes
                }
            }
        }
    }

    /// Dedicated list for transfer types so the list is driven by our state and always shows when data is loaded.
    private var transferTypeListView: some View {
        let source = transferTypeSource
        return GeometryReader { _ in
            ZStack(alignment: .top) {
                Image(.backgraundBlur)
                    .resizable()
                    .ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        Text("Choose Transfer Type")
                            .customFont(font: .robotoBold, size: .title2)
                            .foregroundStyle(.primaryText)
                        Spacer()
                        RoundIconButton(image: Image(systemName: "xmark"), imageSize: CGSize(width: 12, height: 12)) {
                            router.pop()
                        }
                    }
                    .padding(.horizontal, 27)
                    .padding(.top, 23)
                    .padding(.bottom, 16)
                    .background(.primaryBackground)
                    ScrollView {
                        if source.isEmpty {
                            Text("No transfer types found")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.tertiaryText)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                        } else {
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(Array(source.enumerated()), id: \.offset) { index, typeValue in
                                    Button {
                                        viewModel.selectedWireTransferType = typeValue
                                        router.pop()
                                    } label: {
                                        HStack {
                                            Text(viewModel.wireTransferTypeDisplayName(typeValue))
                                                .customFont(font: .robotoBold, size: .headline)
                                                .foregroundStyle(.primaryText)
                                            Spacer()
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(viewModel.selectedWireTransferType == typeValue ? Color.white.opacity(0.15) : Color.clear)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    if index < source.count - 1 {
                                        Divider()
                                            .background(.white.opacity(0.1))
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
                .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }

    private var transferTypeSource: [String] {
        if !localTransferTypes.isEmpty { return localTransferTypes }
        return viewModel.wireTransferTypes
    }

    private var displayItems: [ExchangeCurrency] {
        switch mode {
        case .currency:
            return viewModel.availableCurrencies.map {
                ExchangeCurrency(
                    id: currencyId($0.id),
                    code: $0.code,
                    name: $0.name,
                    symbol: $0.code,
                    logo: "",
                    decimal: 2,
                    balance: nil,
                    balanceUsd: nil
                )
            }
        case .transferType:
            // Use viewModel types when local not yet synced so list shows if already loaded (e.g. from parent onChange).
            let source = localTransferTypes.isEmpty ? viewModel.wireTransferTypes : localTransferTypes
            return source.map { typeValue in
                ExchangeCurrency(
                    id: typeValue.hashValue,
                    code: viewModel.wireTransferTypeDisplayName(typeValue),
                    name: viewModel.wireTransferTypeSubtitle(typeValue) ?? "",
                    symbol: "",
                    logo: "",
                    decimal: 0,
                    balance: nil,
                    balanceUsd: nil
                )
            }
        }
    }
    
    private var selectedDisplayItem: ExchangeCurrency? {
        switch mode {
        case .currency:
            guard let selected = viewModel.selectedCurrency else { return nil }
            return ExchangeCurrency(
                id: currencyId(selected.id),
                code: selected.code,
                name: selected.name,
                symbol: selected.code,
                logo: "",
                decimal: 2,
                balance: nil,
                balanceUsd: nil
            )
        case .transferType:
            guard let typeValue = viewModel.selectedWireTransferType else { return nil }
            return ExchangeCurrency(
                id: typeValue.hashValue,
                code: viewModel.wireTransferTypeDisplayName(typeValue),
                name: viewModel.wireTransferTypeSubtitle(typeValue) ?? "",
                symbol: "",
                logo: "",
                decimal: 0,
                balance: nil,
                balanceUsd: nil
            )
        }
    }
    
    private func onSelectItem(_ selected: ExchangeCurrency) {
        switch mode {
        case .currency:
            if let match = viewModel.availableCurrencies.first(where: { $0.code == selected.code }) {
                viewModel.selectedCurrency = match
            }
        case .transferType:
            let source = localTransferTypes.isEmpty ? viewModel.wireTransferTypes : localTransferTypes
            if let typeValue = source.first(where: { viewModel.wireTransferTypeDisplayName($0) == selected.code }) {
                viewModel.selectedWireTransferType = typeValue
            }
        }
        DispatchQueue.main.async { router.pop() }
    }

    private func currencyId(_ id: UUID) -> Int {
        abs(id.hashValue)
    }
}

struct DepositSelectCurrencyView_Previews: PreviewProvider {
    static var previews: some View {
        DepositSelectCurrencyView(viewModel: DepositCashViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

