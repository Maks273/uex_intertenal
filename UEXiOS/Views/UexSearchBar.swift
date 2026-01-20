//
//  UexSearchBar.swift
//  UEXiOS
//
//  Created by Maks Paidych on 20.01.2026.
//

import SwiftUI

struct UexSearchBar: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 11) {
            Image(.searchIc)
            
            TextField("", text: $searchText)
                .placeholder(when: searchText.isEmpty) {
                    Text("Search")
                        .customFont(font: .robotoMedium, size: .body)
                        .foregroundStyle(.tertiaryText)
                }
                .customFont(font: .robotoMedium, size: .body)
                .foregroundStyle(.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.trailing, 10)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
