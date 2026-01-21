//
//  FilterSelectionSheetView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 19.01.2026.
//

import SwiftUI


struct FilterSelectionSheetView: View {
    let title: String
    let headerTitle: String
    let searchPlaceholder: String
    @Binding var searchText: String
    let options: [String]
    @Binding var selectedValue: String
    let onClose: () -> Void
    let onSelectionChanged: () -> Void
    
    private var filteredOptions: [String] {
        let filtered = searchText.isEmpty
            ? options
            : options.filter { $0.localizedCaseInsensitiveContains(searchText) }
        return filtered.filter { !$0.localizedCaseInsensitiveContains(headerTitle) }
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    onClose()
                }
            
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Button {
                        onClose()
                    } label: {
                        Image(.closeIc)
                            .renderingMode(.template)
                            .foregroundStyle(.primaryText)
                            .frame(width: 16, height: 16)
                            .padding(8)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                .background(Color.white.opacity(0.04))
                
                HStack(spacing: 10) {
                    Image(.searchIc)
                        .renderingMode(.template)
                        .foregroundStyle(.tertiaryText)
                    
                    TextField(searchPlaceholder, text: $searchText)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.06))
                .clipShape(Capsule())
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                
                ScrollView {
                    VStack(spacing: 0) {
                        Button {
                            selectedValue = headerTitle
                            onSelectionChanged()
                            onClose()
                        } label: {
                            HStack() {
                                Text(headerTitle)
                                    .customFont(font: .robotoRegular, size: .footnote)
                                    .foregroundStyle(.primaryText)
                                
                                Spacer()
                                
                                if selectedValue == headerTitle {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.primaryBlue)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.06))
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Divider()
                            .background(Color.white.opacity(0.06))
                        
                        ForEach(filteredOptions, id: \.self) { option in
                            Button {
                                selectedValue = option
                                onSelectionChanged()
                                onClose()
                            } label: {
                                HStack {
                                    Text(option)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                    
                                    Spacer()
                                    
                                    if selectedValue == option {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryGreen)
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(selectedValue == option ? Color.primaryBlue.opacity(0.15) : Color.clear)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Divider()
                                .background(Color.white.opacity(0.06))
                        }
                    }
                }
                .frame(maxHeight: 420)
            }
            .background(.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 20)
        }
    }
}
