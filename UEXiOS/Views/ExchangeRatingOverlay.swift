//
//  ExchangeRatingOverlay.swift
//  UEXiOS
//
//  Created by Maks Paidych on 15.01.2026.
//

import SwiftUI

struct ExchangeRatingOverlay: View {
    @Binding var isPresented: Bool
    @Binding var rating: Int
    @Binding var note: String
    let onSubmit: (Int, String) async -> Bool
    @State private var isSubmitting: Bool = false
    
    private var ratingTitle: String {
        switch rating {
        case 5: return "Excellent"
        case 4: return "Great"
        case 3: return "Good"
        case 2: return "Fair"
        case 1: return "Poor"
        default: return ""
        }
    }

    private var trimmedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSubmit: Bool {
        rating > 0 && (rating == 5 || !trimmedNote.isEmpty)
    }
    
    var body: some View {
        ZStack {
            VisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
                .ignoresSafeArea()
            
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            
            VStack(alignment: .center) {
                HStack {
                    Spacer()
                    Text("Rate your experience")
                        .customFont(font: .robotoBold, size: .headline)
                        .foregroundStyle(.primaryText)
                        .padding(.trailing, 25)
                    
                    RoundIconButton(
                        image: Image(systemName: "xmark"),
                        imageSize: CGSize(width: 12, height: 12),
                    ) {
                        isPresented = false
                    }
                }
                
                
                Text("Help us make UEX better.")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
                
                HStack(spacing: 20) {
                    ForEach(1...5, id: \.self) { value in
                        Image(rating >= value ? .starFilled : .starEmpty)
                            .foregroundStyle(rating >= value ? Color.yellow : Color.white.opacity(0.25))
                            .font(.system(size: 22))
                            .onTapGesture {
                                rating = value
                            }
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                if rating == 0 {
                    Text("How many stars would you give?")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                } else {
                    Text(ratingTitle)
                        .customFont(font: .robotoRegular, size: .headline)
                        .foregroundStyle(.primaryText)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Share your thoughts (optional)")
                            .customFont(font: .robotoBold, size: .headline)
                            .foregroundStyle(.primaryText)
                        
                        Text("Tell us what you liked, or what we could improve.")
                            .customFont(font: .robotoRegular, size: .body)
                            .foregroundStyle(.tertiaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)
                    
                    TextEditor(text: $note)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                        .frame(height: 90)
                        .padding(8)
                        .background(Color.black.opacity(0.35))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .overlay(alignment: .topLeading) {
                            if note.isEmpty {
                                Text("Write your note...")
                                    .customFont(font: .robotoRegular, size: .headline)
                                    .foregroundStyle(.tertiaryText)
                                    .padding(.top, 14)
                                    .padding(.leading, 12)
                            }
                        }
                }
                
                Button {
                    guard canSubmit, !isSubmitting else { return }
                    isSubmitting = true
                    Task {
                        let success = await onSubmit(rating, trimmedNote)
                        isSubmitting = false
                        if success {
                            isPresented = false
                        }
                    }
                } label: {
                    if isSubmitting {
                        TwoCircleSpinner(size: 18, lineWidth: 2, bgColor: .white.opacity(0.2), highlightColor: .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .buttonStyle(.primary)
                    } else {
                        Text("Submit review")
                            .padding(.vertical, 5)
                            .customFont(font: .robotoBold, size: .headline)
                            .buttonStyle(.primary)
                    }
                }
                .disabled(!canSubmit || isSubmitting)
                .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(Color.primaryBackground.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 30))
            .overlay {
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.primaryGreenBorder.opacity(0.1), lineWidth: 1)
            }
            .padding(.horizontal, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusCancellable()
    }
}

#if DEBUG
#Preview("Exchange Rating Overlay") {
    struct ExchangeRatingOverlayPreviewWrapper: View {
        @State private var isPresented = true
        @State private var rating: Int = 0
        @State private var note: String = ""
        
        var body: some View {
            ZStack {
                Image(.background2Ic)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                
                ExchangeRatingOverlay(
                    isPresented: $isPresented,
                    rating: $rating,
                    note: $note,
                    onSubmit: { _, _ in true }
                )
            }
        }
    }
    
    return ExchangeRatingOverlayPreviewWrapper()
}
#endif
