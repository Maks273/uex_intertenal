//
//  WithdrawCashConfirmView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI
import UIKit

private let codeLength = 6
private let verificationSectionId = "verificationSection"

struct WithdrawCashConfirmView: View {
    @EnvironmentObject var router: Router
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var viewModel: WithdrawCashViewModel
    @State private var showTwoFactorOverlay = false
    @State private var scrollProxy: ScrollViewProxy?
    @State private var keyboardHeight: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Image(.background2Ic)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()

                VStack(spacing: DesignSystem.Spacing.l) {
                    UexNavigationView(title: "Confirm Your Withdraw") {
                        router.pop()
                    }
                    .padding(.horizontal, 23)

                    ScrollViewReader { proxy in
                        PaddedScrollView(
                            ignoresKeyboardSafeArea: false,
                            verticalPadding: 0,
                            horizontalPadding: DesignSystem.Spacing.xxl
                        ) {
                            VStack(spacing: 18) {
                                if let method = viewModel.selectedPaymentMethod {
                                    PaymentMethodCardView(method: method.displayMethod, imageURL: method.logoUrl)
                                }

                                KeyValueListView(backgroundColor: .clear) {
                                    KeyValueRowView(title: "Payment Method", value: viewModel.selectedPaymentMethod?.label ?? "-")

                                    ForEach(viewModel.paymentMethodContactRows.indices, id: \.self) { index in
                                        let row = viewModel.paymentMethodContactRows[index]
                                        KeyValueRowView(title: row.title, value: row.value)
                                    }

                                    KeyValueRowView(title: "Withdraw Amount", value: viewModel.withdrawAmountText)
                                    KeyValueRowView(title: "Fee", value: viewModel.totalFeeText, showsDivider: false)
                                    KeyValueRowView(
                                        title: "Total",
                                        value: viewModel.totalText,
                                        titleColor: .primaryLightBlue,
                                        valueColor: .primaryLightBlue,
                                        showsDivider: false,
                                        isHighlighted: true
                                    )
                                    .padding(.vertical, 5)
                                    .padding(.horizontal, -12)
                                }

                                verificationSection(geometry: geometry)
                                    .id(verificationSectionId)

                                Button {
                                    showTwoFactorOverlay = true
                                } label: {
                                    HStack(spacing: 12) {
                                        if viewModel.isSubmitting {
                                            PrimaryButtonSpinner()
                                        }
                                        Text("Confirm & Withdraw")
                                    }
                                    .padding(.vertical, 4)
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.primary, isDisabled: viewModel.isSubmitting || viewModel.verificationCode.count != codeLength)
                                .padding(.top, 12)
                            }
                        }
                        .scrollDismissesKeyboard(.immediately)
                        .onAppear { scrollProxy = proxy }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.bottom, keyboardHeight)
            }
            .overlay {
                if showTwoFactorOverlay {
                    TwoFactorWithdrawOverlay(
                        onCancel: { showTwoFactorOverlay = false },
                        onVerifyAndConfirm: { twoFactorCode in
                            showTwoFactorOverlay = false
                            viewModel.setOneTimePasswordForWithdrawal(twoFactorCode)
                            Task { await viewModel.confirmWithdrawal() }
                        }
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .toastable()
        .onAppear {
            viewModel.refreshResendCooldownIfNeeded()
            Task { await viewModel.requestEmailCode() }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.refreshResendCooldownIfNeeded()
            }
        }
        .onChange(of: viewModel.didSubmitWithdrawal) { _, didSubmit in
            guard didSubmit else { return }
            router.push(.withdrawCashComplete(viewModel))
            viewModel.resetSubmissionState()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
            guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            let extraPadding: CGFloat = 48
            withAnimation(.easeOut(duration: 0.25)) {
                keyboardHeight = frame.height + extraPadding
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                scrollProxy?.scrollTo(verificationSectionId, anchor: .bottom)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.25)) {
                keyboardHeight = 0
            }
        }
    }

    private func verificationSection(geometry: GeometryProxy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            verificationSectionHeader
            OTPCodeFieldView(
                code: Binding(
                    get: { viewModel.verificationCode },
                    set: { newValue in
                        let filtered = filterOTPCode(newValue, alphanumeric: true, maxLength: codeLength)
                        viewModel.setVerificationCodes(Array(filtered.map { String($0) }))
                    }
                ),
                allowsAlphanumeric: true,
                addKeyboardToolbar: !showTwoFactorOverlay,
                onDone: {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            )
            resendRow
        }
        .padding(.top, 8)
    }

    private var verificationSectionHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Verify your withdrawal")
                .customFont(font: .robotoBold, size: .title2)
                .foregroundStyle(.primaryText)
            Text("Enter the 6-character verification code sent to \(viewModel.verificationEmail ?? "your email").")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.primaryText)
        }
    }

    private var resendRow: some View {
        HStack(spacing: 8) {
            if viewModel.resendCooldownRemaining > 0 {
                let m = viewModel.resendCooldownRemaining / 60
                let s = viewModel.resendCooldownRemaining % 60
                Text("Resend available in \(m):\(s < 10 ? "0" : "")\(s)")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            } else {
                Button {
                    Task { await viewModel.requestEmailCode() }
                } label: {
                    Text("Resend")
                        .customFont(font: .robotoBold, size: .footnote)
                        .foregroundStyle(.primaryLightBlue)
                }
                .disabled(viewModel.isSendingEmailCode)
            }
        }
    }
}

