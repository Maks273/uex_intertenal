//
//  KycRequirementsView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 2026-01-30.
//

import SwiftUI

struct KycRequirementsView: View {
    let title: String
    let items: [String]
    var labelWidth: CGFloat? = 140

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Spacer()
                
                Text(title)
                    .customFont(font: .robotoBold, size: .title2)
                    .foregroundStyle(.primaryText)
                
                Spacer()
            }
            
            ForEach(parsedItems.indices, id: \.self) { index in
                let item = parsedItems[index]
                if let detail = item.detail, !detail.isEmpty {
                    HStack(alignment: .center, spacing: 0) {
                        Text("• \(item.title)")
                            .customFont(font: .robotoBold, size: .footnote)
                            .foregroundStyle(.primaryText)
                            .frame(width: labelWidth, alignment: .leading)

                        Text(detail)
                            .customFont(font: .robotoRegular, size: .footnote)
                            .foregroundStyle(.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    Text("• \(item.title)")
                        .customFont(font: .robotoRegular, size: .body)
                        .foregroundStyle(.primaryText)
                }
            }
        }
        .padding(.top, 6)
    }

    private var parsedItems: [RequirementItem] {
        items.map { RequirementItem(from: $0) }
    }
}

#Preview("Requirements - Two Columns") {
    KycRequirementsView(title: "Photo requirements:", items: [
        "Clarity — The photo should be clear, without blurriness or shadows.",
        "Full visibility — The document must be fully visible and not tilted.",
        "Lighting — The photo should be well-lit, without reflections.",
        "Format — The photo should be in .jpg, .jpeg, or .png format."
    ])
    .padding()
    .background(Color.primaryBackground)
}

#Preview("Requirements - Bullets") {
    KycRequirementsView(title: "Photo requirements:", items: [
        "The photo should be clear, without blur or glare",
        "The document must be fully visible and not cropped"
    ])
    .padding()
    .background(Color.primaryBackground)
}


private struct RequirementItem {
    let title: String
    let detail: String?

    init(from raw: String) {
        let separator = " — "
        if let range = raw.range(of: separator) {
            title = String(raw[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            detail = String(raw[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            title = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            detail = nil
        }
    }
}
