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
    let emptyTitleText: String
    let emptySubTitleText: String
    let onClose: () -> Void
    var headerHorizontalPadding: CGFloat = 20
    var headerVerticalPadding: CGFloat = 10
    var contentHorizontalPadding: CGFloat = 20
    @ViewBuilder let rowContent: (Item, Bool) -> RowContent
    
    var body: some View {
        VStack(spacing: 16) {
            header
            
            if showsSearch {
                UexSearchBar(searchText: $searchText)
                    .padding(.horizontal, contentHorizontalPadding)
            }
            
            if items.isEmpty {
                VStack(spacing: 5) {
                    Text(emptyTitleText)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                        .multilineTextAlignment(.center)
                    
                    Text(emptySubTitleText)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, headerHorizontalPadding)
                }
                .padding(.top, 40)
                
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(items) { item in
                            let isSelected = selectedItem == item
                            Button {
                                selectedItem = item
                            } label: {
                                rowContent(item, selectedItem == item)
                                    .padding(.horizontal, contentHorizontalPadding)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected ? Color.white.opacity(0.1) : Color.clear)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            
                            Divider()
                                .background(Color.white.opacity(0.06))
                                .padding(.horizontal, -contentHorizontalPadding)
                        }
                    }
                }
            }
        }
        .padding(.top, headerVerticalPadding)
        .background(Color.primaryBackground)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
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
        .padding(.horizontal, headerHorizontalPadding)
    }
}

