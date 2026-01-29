//
//  ChooseWithdrawalTypeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct ChooseWithdrawalTypeView: View {
    @EnvironmentObject var router: Router
    @ObservedObject var viewModel: WithdrawalSettingsViewModel
    @State private var searchText: String = ""
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                SimpleSelectionListView(
                    title: "Choose withdrawal type",
                    showsSearch: false,
                    searchText: $searchText,
                    selectedItem: Binding(
                        get: { viewModel.selectedPaymentMethod.map { SelectionPaymentMethodWrapper(method: $0) } },
                        set: { newValue in
                            if let method = newValue?.method {
                                viewModel.selectPaymentMethod(method)
                            } else {
                                viewModel.selectedPaymentMethod = nil
                                viewModel.selectedWithdrawalType = nil
                            }
                        }
                    ),
                    items: viewModel.availablePaymentMethods.map { SelectionPaymentMethodWrapper(method: $0) },
                    emptyTitleText: "No withdrawal types available",
                    emptySubTitleText: "",
                    onClose: { router.pop() },
                    headerVerticalPadding: 20,
                ) { item, isSelected in
                    HStack {
                        Text(item.method.label)
                            .customFont(font: .robotoRegular, size: .headline)
                            .foregroundStyle(.primaryText)
                        Spacer()
                    }
                    .padding(.vertical, 14)
                }
            }
            .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
            .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
            .frame(maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(edges: .bottom)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .navigationBarHidden(true)
        .onChange(of: viewModel.selectedPaymentMethod) { _, _ in
            router.pop()
        }
        .task {
            await viewModel.loadPaymentMethods()
        }
    }
}

private struct SelectionPaymentMethodWrapper: Identifiable, Equatable {
    let method: WithdrawalPaymentMethodResponse
    var id: Int { method.id }
}

struct ChooseWithdrawalTypeView_Previews: PreviewProvider {
    static var previews: some View {
        ChooseWithdrawalTypeView(viewModel: WithdrawalSettingsViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

