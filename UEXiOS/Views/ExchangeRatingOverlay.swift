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
            
            VStack(spacing: 14) {
                HStack {
                    Spacer()
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.primaryText)
                            .font(.system(size: 14, weight: .medium))
                            .frame(width: 18, height: 18)
                            .padding(10)
                            .background(.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                }
                
                Text("Rate your experience")
                    .customFont(font: .robotoBold, size: .headline)
                    .foregroundStyle(.primaryText)
                
                Text("Help us make UEX better.")
                    .customFont(font: .robotoRegular, size: .footnote)
                    .foregroundStyle(.tertiaryText)
                
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { value in
                        Image(systemName: rating >= value ? "star.fill" : "star")
                            .foregroundStyle(rating >= value ? Color.yellow : Color.white.opacity(0.25))
                            .font(.system(size: 22))
                            .onTapGesture {
                                rating = value
                            }
                    }
                }
                .padding(.vertical, 4)
                
                if rating == 0 {
                    Text("How many stars would you give?")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                } else {
                    Text(ratingTitle)
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Share your thoughts (optional)")
                            .customFont(font: .robotoBold, size: .body)
                            .foregroundStyle(.primaryText)
                        
                        Text("Tell us what you liked, or what we could improve.")
                            .customFont(font: .robotoRegular, size: .footnote)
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
                        .overlay(alignment: .topLeading) {
                            if note.isEmpty {
                                Text("Write your note...")
                                    .customFont(font: .robotoRegular, size: .body)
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
                        ProgressView()
                            .buttonStyle(.primary)
                    } else {
                        Text("Submit review")
                            .buttonStyle(.primary)
                    }
                }
                .disabled(!canSubmit || isSubmitting)
                .padding(.top, 6)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(Color.primaryBackground.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusCancellable()
    }
}

