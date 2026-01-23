//
//  SimpleSelectionListView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

struct SimpleSelectionListView<Item: Identifiable & Equatable, RowContent: View>: View {
    let title: String
    let showsSearch: Bool
    @Binding var searchText: String
    @Binding var selectedItem: Item?
    let items: [Item]
    let emptyText: String
    let onClose: () -> Void
    var headerHorizontalPadding: CGFloat = 20
    var headerVerticalPadding: CGFloat = 10
    @ViewBuilder let rowContent: (Item, Bool) -> RowContent
    
    var body: some View {
        VStack(spacing: 16) {
            header
            
            if showsSearch {
                UexSearchBar(searchText: $searchText)
                    .padding(.horizontal, 20)
            }
            
            if items.isEmpty {
                Text(emptyText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)
                
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(items) { item in
                            Button {
                                selectedItem = item
                            } label: {
                                rowContent(item, selectedItem == item)
                            }
                            .buttonStyle(.plain)
                            
                            Divider()
                                .background(Color.white.opacity(0.06))
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .padding(.top, headerVerticalPadding)
        .background(Color.primaryBackground)
    }
    
    private var header: some View {
        HStack {
            Text(title)
                .customFont(font: .robotoBold, size: .title3)
                .foregroundStyle(.primaryText)
            
            Spacer()
            
            Button {
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .foregroundStyle(.primaryText)
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.08))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, headerHorizontalPadding)
    }
}

