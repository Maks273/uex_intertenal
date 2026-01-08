//
//  FilterDropdownView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 08.01.2026.
//

import SwiftUI

struct FilterDropdownView: View {
    let title: String
    @Binding var selectedValue: String
    let options: [String]
    let onSelectionChanged: () -> Void
    
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Text(selectedValue)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Image(.dropdownDownArrowIc)
                        .resizable()
                        .frame(width: 16, height: 16)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .animation(.easeInOut, value: isExpanded)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            if isExpanded {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(options, id: \.self) { option in
                            Button {
                                selectedValue = option
                                withAnimation {
                                    isExpanded = false
                                }
                                onSelectionChanged()
                            } label: {
                                HStack {
                                    Text(option)
                                        .customFont(font: .robotoRegular, size: .body)
                                        .foregroundStyle(.primaryText)
                                    
                                    Spacer()
                                    
                                    if selectedValue == option {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.primaryBlue)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(selectedValue == option ? .white.opacity(0.05) : .clear)
                            }
                        }
                    }
                }
                .frame(height: 300)
                .background(.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.top, 4)
            }
        }
    }
}

#Preview {
    FilterDropdownView(
        title: "All Status",
        selectedValue: .constant("All Status"),
        options: ["All Status", "Pending", "Success", "Failed", "Canceled", "Processing", "Completed"],
        onSelectionChanged: {}
    )
    .padding()
    .background(.primaryBackground)
    .gradientBackground()
}
