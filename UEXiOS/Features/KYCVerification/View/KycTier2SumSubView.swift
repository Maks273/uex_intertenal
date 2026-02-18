//
//  KycTier2SumSubView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026/02/11.
//

import SwiftUI

struct KycTier2SumSubView: View {
    let api: APIManagerProtocol
    var isVerified: Bool = false
    @State private var isLaunching = false
    @State private var rejectedStatus: SumSubRejectedStatusResponse?
    @State private var rejectedStatusLoading = false

    private var isRejected: Bool {
        guard let r = rejectedStatus else { return false }
        let answer = (r.reviewAnswer ?? "").uppercased()
        if answer == "RED" { return true }
        if let comment = r.moderationComment, !comment.isEmpty { return true }
        if let labels = r.rejectLabels, !labels.isEmpty { return true }
        return false
    }

    var body: some View {
        Group {
            if isVerified {
                VStack(spacing: 24) {
                    Spacer(minLength: 40)
                    KycStatusCard(status: .verified)
                        .padding(.horizontal, 24)
                    Spacer(minLength: 100)
                }
            } else {
                tier2Content
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            if !isVerified { loadRejectedStatus() }
        }
    }

    private var tier2Content: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 40)

            Text("Complete your identity verification with our secure partner to unlock KYC Tier 2.")
                .customFont(font: .robotoRegular, size: .body)
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            if rejectedStatusLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
            } else if isRejected, let r = rejectedStatus {
                rejectedStatusCard(r)
                    .padding(.horizontal, 24)
            }

            PrimaryActionButton(
                title: "Start verification",
                verticalPaddingsForText: 2
            ) {
                launchSumSub()
            }
            .disabled(isLaunching)
            .padding(.horizontal, 24)
            .padding(.top, 8)

            if isLaunching {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.9)
                    .padding(.top, 8)
            }

            Spacer(minLength: 100)
        }
    }

    @ViewBuilder
    private func rejectedStatusCard(_ r: SumSubRejectedStatusResponse) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.white)
                Text("Verification was not approved")
                    .customFont(font: .robotoBold, size: .subheadline)
                    .foregroundStyle(.primaryText)
            }
            if let comment = r.moderationComment, !comment.isEmpty {
                Text(comment)
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
            if let labels = r.rejectLabels, !labels.isEmpty {
                Text(labels.joined(separator: ", "))
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        }
    }

    private func loadRejectedStatus() {
        rejectedStatusLoading = true
        Task {
            do {
                let response = try await api.getSumSubRejectedStatus()
                await MainActor.run {
                    rejectedStatus = response
                    rejectedStatusLoading = false
                }
            } catch {
                await MainActor.run {
                    rejectedStatusLoading = false
                    rejectedStatus = nil
                }
            }
        }
    }

    private func launchSumSub() {
        isLaunching = true
        Task {
            await SumSubLauncher(api: api).launch(onDismiss: {
                loadRejectedStatus()
            })
            await MainActor.run {
                isLaunching = false
            }
        }
    }
}

#Preview {
    KycTier2SumSubView(api: MockApiManager())
        .padding()
        .background(Color.primaryBackground)
}
