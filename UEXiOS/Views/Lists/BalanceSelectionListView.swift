//
//  BalanceSelectionListView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 22.01.2026.
//

import SwiftUI

struct BalanceSelectionListView: View {
    let title: String
    let emptyText: String
    let loadingState: LoadingState
    let onBack: () -> Void
    let onRefresh: (() async -> Void)?
    
    @Binding var searchText: String
    @Binding var selectedItem: Balance?
    let balances: [Balance]
    let titleText: (Balance) -> String
    let imageURL: (Balance) -> URL?
    let currencyCode: (Balance) -> String
    /// When set, called after a row tap (so parent can e.g. push). Use when returning to this screen must allow tapping the same item again.
    var onItemSelected: ((Balance) -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            UexNavigationView(title: title) {
                onBack()
            }
            .padding(.horizontal, 23)
            
            UexSearchBar(searchText: $searchText)
                .padding(.horizontal, 23)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if balances.isEmpty {
                        Spacer()
                        
                        Text(emptyText)
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.tertiaryText)
                            .padding(.all, 20)
                            .frame(maxWidth: .infinity)
                        
                        Spacer()
                    } else {
                        ForEach(Array(balances.enumerated()), id: \.element.id) { index, item in
                            CryptoBalanceItemView(
                                title: titleText(item),
                                isSelected: selectedItem?.id == item.id,
                                showTopDivider: index == 0,
                                imageURL: imageURL(item),
                                currencyCode: currencyCode(item),
                                onTap: {
                                    selectedItem = item
                                    onItemSelected?(item)
                                }
                            )
                        }
                    }
                }
                .overlay(alignment: .center) {
                    if loadingState == .loading {
                        TwoCircleSpinner(
                            size: 48,
                            lineWidth: 8,
                            bgColor: .gray.opacity(0.3),
                            highlightColor: .blue
                        )
                    }
                }
            }
            .refreshable {
                if let onRefresh {
                    await onRefresh()
                }
            }
        }
        .background(
            Image(.background2Ic)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden()
    }
}

