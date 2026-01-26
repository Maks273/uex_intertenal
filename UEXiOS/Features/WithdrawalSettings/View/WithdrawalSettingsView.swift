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
        ZStack {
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
                
                PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                    VStack(spacing: 20) {
                        filterRow
                        
                        if viewModel.filteredMethods.isEmpty {
                            emptyState
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.filteredMethods) { method in
                                    PaymentMethodListCard(method: method)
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
            .padding(.top)
        }
        .navigationBarHidden(true)
        .task {
            guard loadOnAppear else { return }
            await viewModel.loadData()
        }
    }
    
    private var filterRow: some View {
        HStack(spacing: 12) {
            Menu {
                ForEach(WithdrawalSettingsFilter.allCases) { filter in
                    Button(filter.rawValue) {
                        viewModel.selectedFilter = filter
                    }
                }
            } label: {
                SelectionFieldView(
                    title: "",
                    value: viewModel.selectedFilter.rawValue,
                    placeholder: "",
                    variant: .large,
                    isInteractive: false
                )
            }
            
            Spacer()
            
            PrimaryActionButton(title: "+ Add") {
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
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 23)
        }
        .padding(.top, 40)
    }
}

private struct PaymentMethodListCard: View {
    let method: WithdrawalSettingItem
    
    var body: some View {
        HStack(spacing: 12) {
            PaymentMethodCardView(method: method.displayMethod, imageURL: method.logoUrl)
        }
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

