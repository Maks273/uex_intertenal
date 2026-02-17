//
//  TwoFactorVerifyCodeView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 04.02.2026.
//

import SwiftUI


struct TwoFactorVerifyCodeView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: TwoFactorVerificationViewModel
    @State private var suppressKeyboardRefocus = false
    private let boxAmount = 6

    init(viewModel: TwoFactorVerificationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    private func dismissKeyboardAndPop() {
        viewModel.hideKeyboard()
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        router.pop()
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    UexNavigationView(title: "") {
                        dismissKeyboardAndPop()
                    }

                    PaddedScrollView(verticalPadding: 0, horizontalPadding: 20) {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("2-FACTOR AUTHENTICATION")
                                .customFont(font: .robotoBold, size: .titleXL)
                                .foregroundStyle(.primaryText)
                                .kerning(1.2)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Use the code from the")
                                    .customFont(font: .robotoBold, size: .body)
                                    .foregroundStyle(.primaryText)

                                HStack(spacing: 8) {
                                    Image(.googleAuthIc)
                                    Text("Google Authenticator app:")
                                        .customFont(font: .robotoBold, size: .body)
                                        .foregroundStyle(.primaryText)
                                }
                            }

                            HStack(spacing: 12) {
                                ForEach(0..<boxAmount, id: \.self) { index in
                                    VerficationTextField(
                                        text: Binding(
                                            get: { viewModel.codes[index] },
                                            set: { viewModel.setCode(at: index, value: $0) }
                                        ),
                                        isFirstResponder: viewModel.isFirstResponders[index],
                                        suppressRefocus: suppressKeyboardRefocus,
                                        allowPasteboardCheck: index == 0,
                                        onChanged: { _ in
                                            let nextIndex = index + 1
                                            DispatchQueue.main.async {
                                                viewModel.changeFirstResponder(nextIndex)
                                            }
                                        },
                                        onDelete: { wasEmpty in
                                            let idx = index
                                            DispatchQueue.main.async {
                                                if idx > 0 {
                                                    if wasEmpty {
                                                        viewModel.setCode(at: idx - 1, value: "")
                                                    }
                                                    viewModel.changeFirstResponder(idx - 1)
                                                } else {
                                                    viewModel.changeFirstResponder(0)
                                                }
                                            }
                                        },
                                        onDone: {
                                            suppressKeyboardRefocus = true
                                            viewModel.hideKeyboard()
                                            hideKeyboard()
                                        },
                                        onPaste: { digits in
                                            let digitsToUse = String(digits.prefix(6))
                                            let newCodes = (0..<6).map { i in
                                                i < digitsToUse.count
                                                    ? String(digitsToUse[digitsToUse.index(digitsToUse.startIndex, offsetBy: i)])
                                                    : ""
                                            }
                                            DispatchQueue.main.async {
                                                viewModel.setCodes(newCodes)
                                                viewModel.changeFirstResponder(max(0, min(digitsToUse.count, 6) - 1))
                                            }
                                            UIPasteboard.general.string = ""
                                        }
                                    )
                                    .frame(
                                        width: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19),
                                        height: max(0, CGFloat(geometry.size.width / CGFloat(boxAmount)) - 19)
                                    )
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        suppressKeyboardRefocus = false
                                        viewModel.changeFirstResponder(index)
                                    }
                                }
                            }
                            .onChange(of: viewModel.isFirstResponders) { _, _ in
                                if viewModel.isFirstResponders.contains(true) {
                                    suppressKeyboardRefocus = false
                                }
                            }
/*
                            Button {
                                viewModel.rememberDevice.toggle()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(viewModel.rememberDevice ? .checkboxSelectedIc : .checkBoxIc)
                                    Text("Remember me in this browser for 1 week")
                                        .customFont(font: .robotoRegular, size: .footnote)
                                        .foregroundStyle(.primaryText)
                                }
                            }
                            .buttonStyle(.plain)
*/
                            HStack(spacing: 12) {
                                SecondaryActionButton(title: "Back", showsBorder: false) {
                                    dismissKeyboardAndPop()
                                }
                                .frame(height: 44)

                                PrimaryActionButton(title: "Verify", isDisabled: viewModel.code.count != boxAmount) {
                                    Task {
                                        let ok = await viewModel.submit()
                                        if ok {
                                            await MainActor.run {
                                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                            }
                                            router.pop(count: viewModel.popCountOnSuccess)
                                        }
                                    }
                                }
                                .frame(height: 44)
                            }
                            .padding(.top, 8)
                        }
                        .padding(.top, 16)
                    }
                    .frame(height: geometry.size.height, alignment: .top)
                }
            }
        }
        .navigationBarHidden(true)
        .toastable()
        .onDisappear {
            viewModel.hideKeyboard()
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
