//
//  TwoFactorMethodSheet.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI


struct TwoFactorMethodSheet: View {
    @Binding var selectedMethod: TwoFactorMethod
    let onClose: () -> Void
    @State private var searchText: String = ""

    var body: some View {
        ZStack(alignment: .top) {
            Image(.backgraundBlur)
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 16) {
                SimpleSelectionListView(
                    title: "Security confirmation method",
                    showsSearch: false,
                    searchText: $searchText,
                    selectedItem: Binding(
                        get: { TwoFactorMethodWrapper(method: selectedMethod) },
                        set: { newValue in
                            if let method = newValue?.method {
                                selectedMethod = method
                            }
                            onClose()
                        }
                    ),
                    items: TwoFactorMethod.allCases.map { TwoFactorMethodWrapper(method: $0) },
                    emptyTitleText: "",
                    emptySubTitleText: "",
                    onClose: onClose,
                    headerVerticalPadding: 20
                ) { item, isSelected in
                    HStack {
                        Text(item.method.title)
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
            .padding(.top, 30)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

private struct TwoFactorMethodWrapper: Identifiable, Equatable {
    let method: TwoFactorMethod
    var id: String { method.id }
}

#if DEBUG
private struct TwoFactorMethodSheetPreviewWrapper: View {
    @State private var selected: TwoFactorMethod = .googleAuthenticator
    @State private var isPresented: Bool = true

    var body: some View {
        ZStack {
            Image(.backgraundBlur)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            if isPresented {
                TwoFactorMethodSheet(selectedMethod: $selected) {
                    isPresented = false
                }
            }
        }
    }
}

#Preview("TwoFactorMethodSheet") {
    TwoFactorMethodSheetPreviewWrapper()
}
#endif


