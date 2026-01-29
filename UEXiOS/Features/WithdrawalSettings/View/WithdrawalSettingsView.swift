//
//  WithdrawalSettingsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct WithdrawalSettingsView: View {
    @EnvironmentObject var router: Router
    @StateObject var viewModel: WithdrawalSettingsViewModel
    var loadOnAppear: Bool = true
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    UexNavigationView(title: "Withdrawal Setting") {
                        router.pop()
                    }
                    
                    Text("All the options you have or can create to withdraw from your wallet")
                        .customFont(font: .robotoRegular, size: .body)
                        .padding(.horizontal, 23)
                    
                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(spacing: 10) {
                            filterRow
                            
                            if viewModel.filteredMethods.isEmpty {
                                emptyState
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(viewModel.filteredMethods) { method in
                                        PaymentMethodListCardView(method: method)
                                            .onTapGesture {
                                                viewModel.selectedMethod = method
                                                router.push(.withdrawalSettingsEdit(viewModel))
                                            }
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(height: geometry.size.height, alignment: .top)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .navigationBarHidden(true)
        .task {
            guard loadOnAppear else { return }
            await viewModel.loadData()
        }
        .alert("Payment method deleted", isPresented: $viewModel.showDeleteSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("The payment method was deleted successfully.")
        }
    }
    
    private var filterRow: some View {
        HStack(spacing: 12) {
            Menu {
                ForEach(viewModel.availableFilters) { filter in
                    Button(filter.label) {
                        viewModel.selectedFilter = filter
                    }
                }
            } label: {
                SelectionFieldView(
                    title: "",
                    value: viewModel.selectedFilter.label,
                    placeholder: "",
                    variant: .compact,
                    valueFont: viewModel.selectedFilter.id == "all" ? .robotoRegular : nil,
                    valueFontSize: viewModel.selectedFilter.id == "all" ? .headline : nil,
                    valuePaddingVertical: viewModel.selectedFilter.id == "all" ? 12.5 : nil,
                    valuePaddingHorizontal: viewModel.selectedFilter.id == "all" ? 15 : nil,
                    isInteractive: false
                )
            }
            
            Spacer()
            
            PrimaryActionButton(title: "+ Add", verticalPaddingsForText: 3) {
                viewModel.resetForNewMethod()
                router.push(.withdrawalSettingsAdd(viewModel))
            }
            .frame(width: 88)
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus")
                .foregroundStyle(.primaryBlue)
                .padding(17)
                .background(.primaryBlue.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                
            
            Text("Add Withdrawal Methods")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            Text("Once you’ve added a method, you’ll be able to easily withdraw funds to your account at any time")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 23)
        }
        .padding(.top, 40)
    }
}


struct WithdrawalSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            WithdrawalSettingsView(viewModel: WithdrawalSettingsViewModel(api: MockApiManager()))
                .environmentObject(Router())

            WithdrawalSettingsView(
                viewModel: WithdrawalSettingsViewModel(api: MockApiManager()),
                loadOnAppear: false
            )
            .environmentObject(Router())
            .previewDisplayName("Empty State")
        }
    }
}

