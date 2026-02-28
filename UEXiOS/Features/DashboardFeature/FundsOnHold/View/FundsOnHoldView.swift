//
//  FundsOnHoldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 21.01.2026.
//

import SwiftUI

struct FundsOnHoldView: View {
    @StateObject private var viewModel: FundsOnHoldViewModel
    @Binding private var isPresented: Bool

    init(viewModel: FundsOnHoldViewModel, isPresented: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _isPresented = isPresented
    }

    var body: some View {
        GeometryReader { _ in
            ZStack(alignment: .top) {
                Image(.backgraundBlur)
                    .resizable()
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    headerView

                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("These funds can't be used until the hold is released.")
                                .customFont(font: .robotoRegular, size: .body)
                                .foregroundStyle(.primaryText)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Total on hold:")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)
                                
                                Text(viewModel.totalAmountText)
                                    .customFont(font: .robotoBold, size: .titleXL)
                                    .foregroundStyle(.primaryText)
                            }

                            if viewModel.loadingState == .loading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                            } else if let errorMessage = viewModel.errorMessage {
                                Text(errorMessage)
                                    .customFont(font: .robotoRegular, size: .body)
                                    .foregroundStyle(.tertiaryText)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            } else {
                                VStack(spacing: 14) {
                                    ForEach(viewModel.items) { item in
                                        holdItemView(item)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 27)
                        .padding(.bottom, 24)
                    }
                }
                .background(Color.primaryBackground.ignoresSafeArea(edges: .bottom))
                .clipShape(RoundedCorner(radius: 23, corners: [.topLeft, .topRight]))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .bottom)
            }
            .task {
                await viewModel.load()
            }
        }
    }

    private var headerView: some View {
        HStack {
            Text("Funds on hold")
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)

            Spacer()

            RoundIconButton(
                image: Image(systemName: "xmark"),
                imageSize: CGSize(width: 12, height: 12)
            ) {
                isPresented = false
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 23)
        .padding(.bottom, 16)
    }

    private func holdItemView(_ item: HoldItemViewData) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Text(item.title)
                    .customFont(font: .robotoBold, size: .body)
                    .foregroundStyle(.primaryText)
                
                Spacer()
                
                Text(item.amountText)
                    .customFont(font: .robotoRegular, size: .body)
                    .foregroundStyle(.primaryText)
            }

            dividerLine

            ForEach(item.entities, id: \.id) { entity in
                HStack(alignment: .center, spacing: 2) {
                    Text(entity.displayAmount)
                        .customFont(font: .robotoBold, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    Text(entity.displayUnlockAt)
                        .customFont(font: .robotoRegular, size: .footnote)
                        .foregroundStyle(.primaryText)
                }
            }

            dividerLine

            Text(item.description)
                .customFont(font: .robotoRegular, size: .footnote)
                .foregroundStyle(.secondaryText)
        }
        .padding(16)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(Color.green.opacity(0.1))
            .frame(height: 1)
    }
}

#Preview {
    FundsOnHoldView(
        viewModel: FundsOnHoldViewModel(api: MockApiManager()),
        isPresented: .constant(true)
    )
}

