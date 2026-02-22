//
//  SelectionFieldView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 23.01.2026.
//

import SwiftUI

enum SelectionFieldVariant {
    case form
    case large
    case compact
    
    var showsTitle: Bool {
        switch self {
        case .form, .large:
            return true
        case .compact:
            return false
        }
    }
    
    var titleFont: FontName {
        switch self {
        case .form:
            return .robotoRegular
        case .large, .compact:
            return .robotoBold
        }
    }
    
    var titleColor: Color {
        switch self {
        case .form:
            return .secondaryText
        case .large, .compact:
            return .primaryText
        }
    }
    
    var valueFont: FontName {
        switch self {
        case .form:
            return .robotoRegular
        case .large, .compact:
            return .robotoBold
        }
    }
    
    var valueColor: Color {
        switch self {
        case .form:
            return .primaryText
        case .large, .compact:
            return .primaryText
        }
    }
    
    var placeholderColor: Color {
        switch self {
        case .form:
            return .secondaryText
        case .large, .compact:
            return .primaryText
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .form:
            return Color.primaryBackground
        case .large, .compact:
            return Color.white.opacity(0.1)
        }
    }
    
    var cornerRadius: CGFloat {
        switch self {
        case .form:
            return DesignSystem.Radius.l
        case .large, .compact:
            return 35
        }
    }
    
    var leadingPadding: CGFloat {
        switch self {
        case .form:
            return DesignSystem.Spacing.m
        case .large:
            return 20
        case .compact:
            return 15
        }
    }
    
    var trailingPadding: CGFloat {
        switch self {
        case .form:
            return DesignSystem.Spacing.m
        case .large:
            return 15
        case .compact:
            return 12
        }
    }
    
    var verticalPadding: CGFloat {
        switch self {
        case .form:
            return DesignSystem.Spacing.m
        case .large:
            return 14
        case .compact:
            return 10
        }
    }
    
    var showsSpacer: Bool {
        switch self {
        case .form, .large:
            return true
        case .compact:
            return false
        }
    }
    
    var icon: Image {
        switch self {
        case .form:
            return Image(systemName: "chevron.down")
        case .large, .compact:
            return Image(.dropdownDownArrowIc)
        }
    }
    
    var fontSize: FontSize {
        switch self {
        case .form, .large:
            return .headline
        case .compact:
            return .body
        }
    }
    
    var usesBorder: Bool {
        switch self {
        case .form:
            return true
        case .large, .compact:
            return false
        }
    }
}

struct SelectionFieldView: View {
    let title: String?
    let value: String
    let placeholder: String
    let variant: SelectionFieldVariant
    let onTap: () -> Void
    let isInteractive: Bool
    let fieldHeight: CGFloat?
    let showsIcon: Bool
    let valueFontOverride: FontName?
    let valueFontSizeOverride: FontSize?
    let valuePaddingVertical: CGFloat?
    let valuePaddingHorizontal: CGFloat?
    let leadingImageURL: URL?
    let leadingImageCurrencyCode: String?
    
    init(
        title: String? = nil,
        value: String,
        placeholder: String,
        variant: SelectionFieldVariant = .form,
        fieldHeight: CGFloat? = nil,
        showsIcon: Bool = true,
        valueFont: FontName? = nil,
        valueFontSize: FontSize? = nil,
        valuePaddingVertical: CGFloat? = nil,
        valuePaddingHorizontal: CGFloat? = nil,
        leadingImageURL: URL? = nil,
        leadingImageCurrencyCode: String? = nil,
        onTap: @escaping () -> Void
    ) {
        self.title = title
        self.value = value
        self.placeholder = placeholder
        self.variant = variant
        self.onTap = onTap
        self.isInteractive = true
        self.fieldHeight = fieldHeight
        self.showsIcon = showsIcon
        self.valueFontOverride = valueFont
        self.valueFontSizeOverride = valueFontSize
        self.valuePaddingVertical = valuePaddingVertical
        self.valuePaddingHorizontal = valuePaddingHorizontal
        self.leadingImageURL = leadingImageURL
        self.leadingImageCurrencyCode = leadingImageCurrencyCode
    }

    init(
        title: String? = nil,
        value: String,
        placeholder: String,
        variant: SelectionFieldVariant = .form,
        fieldHeight: CGFloat? = nil,
        showsIcon: Bool = true,
        valueFont: FontName? = nil,
        valueFontSize: FontSize? = nil,
        valuePaddingVertical: CGFloat? = nil,
        valuePaddingHorizontal: CGFloat? = nil,
        leadingImageURL: URL? = nil,
        leadingImageCurrencyCode: String? = nil,
        isInteractive: Bool
    ) {
        self.title = title
        self.value = value
        self.placeholder = placeholder
        self.variant = variant
        self.onTap = {}
        self.isInteractive = isInteractive
        self.fieldHeight = fieldHeight
        self.showsIcon = showsIcon
        self.valueFontOverride = valueFont
        self.valueFontSizeOverride = valueFontSize
        self.valuePaddingVertical = valuePaddingVertical
        self.valuePaddingHorizontal = valuePaddingHorizontal
        self.leadingImageURL = leadingImageURL
        self.leadingImageCurrencyCode = leadingImageCurrencyCode
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if variant.showsTitle, let title, !title.isEmpty {
                Text(title)
                    .customFont(font: variant.titleFont, size: variant.fontSize)
                    .foregroundStyle(variant.titleColor)
                    .padding(.leading, 20)
            }
            
            if isInteractive {
                Button(action: onTap) {
                    fieldContent
                }
                .buttonStyle(.plain)
            } else {
                fieldContent
            }
        }
    }

    private var fieldContent: some View {
        HStack {
            if let url = leadingImageURL {
                RemoteImageView(imageUrl: url, currencyCode: leadingImageCurrencyCode)
                    .frame(width: 28, height: 28)
                    .clipShape(Circle())
            }
            Text(value.isEmpty ? placeholder : value)
                .customFont(
                    font: valueFontOverride ?? variant.valueFont,
                    size: valueFontSizeOverride ?? variant.fontSize
                )
                .foregroundStyle(value.isEmpty ? variant.placeholderColor : variant.valueColor)
            
            if variant.showsSpacer {
                Spacer()
            }
            
            if showsIcon {
                variant.icon
                    .foregroundStyle(.secondaryText)
            }
        }
        .padding(.leading, valuePaddingHorizontal ?? variant.leadingPadding)
        .padding(.trailing, valuePaddingHorizontal ?? variant.trailingPadding)
        .padding(.vertical, valuePaddingVertical ?? variant.verticalPadding)
        .frame(height: fieldHeight, alignment: .center)
        .background(variant.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: variant.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: variant.cornerRadius)
                .stroke(Color.white.opacity(DesignSystem.Opacity.subtle), lineWidth: DesignSystem.Border.thin)
                .opacity(variant.usesBorder ? 1 : 0)
        )
    }
}

