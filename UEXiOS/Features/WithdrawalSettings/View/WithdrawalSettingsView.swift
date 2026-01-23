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
    
    var body: some View {
        ZStack {
            Image(.background2Ic)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                UexNavigationView(title: "Withdrawal Setting") {
                    router.pop()
                }
                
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
        }
        .navigationBarHidden(true)
        .task {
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
                HStack {
                    Text(viewModel.selectedFilter.rawValue)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                    Image(systemName: "chevron.down")
                        .foregroundStyle(.secondaryText)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
            }
            
            Spacer()
            
            Button {
                router.push(.withdrawalSettingsAdd(viewModel))
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                    Text("Add")
                }
                .customFont(font: .robotoBold, size: .body)
                .foregroundStyle(.primaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.primaryBlue)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
    }
    
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus.circle")
                .foregroundStyle(.primaryBlue)
                .font(.system(size: 40))
            
            Text("Add Withdrawal Methods")
                .customFont(font: .robotoBold, size: .headline)
                .foregroundStyle(.primaryText)
            
            Text("Once you’ve added a method, you’ll be able to easily withdraw funds to your account at any time")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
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
        .padding(.horizontal, 20)
    }
}

struct WithdrawalSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawalSettingsView(viewModel: WithdrawalSettingsViewModel(api: MockApiManager()))
            .environmentObject(Router())
    }
}

