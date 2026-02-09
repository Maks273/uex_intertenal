//
//  View+Extension.swift
//  UEXiOS
//
//  Created by Maks Paidych on 10.06.2024.
//

import SwiftUI

struct HasKeyboardDoneToolbarHostKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    var hasKeyboardDoneToolbarHost: Bool {
        get { self[HasKeyboardDoneToolbarHostKey.self] }
        set { self[HasKeyboardDoneToolbarHostKey.self] = newValue }
    }
}

extension View {
    func placeholder<Content: View>(when shouldShow: Bool, alignment: Alignment = .leading, @ViewBuilder placeholder: () -> Content) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    @ViewBuilder func buttonStyle(_ style: ButtonStyling, isDisabled: Bool = false) -> some View {
        switch(style) {
        case .primary:
            modifier(PrimaryButton(isDisabled: isDisabled))
        case .secondary(let fontSize):
            modifier(SecondaryButton(fontSize: fontSize))
        }
    }
    
    func customFont(font: FontName = .robotoRegular, size: FontSize = .body, sizeValue: Int? = nil) -> some View {
        modifier(CustomFontModifier(font: font, size: size, sizeValue: sizeValue))
    }
    
    func gradientBackground() -> some View {
        modifier(UexGradientBackgroundModifier())
    }
    
    func gradientBackground2() -> some View {
        modifier(UexGradientBackground2Modifier())
    }

    func keyboardPinnedToTop() -> some View {
        modifier(KeyboardPinnedToTopModifier())
    }
    
    func focusCancellable() -> some View {
        ModifiedContent(content: self, modifier: FocusCancellable())
    }
    
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}

struct KeyboardPinnedToTopModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct UexGradientBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Image(.backgraundIc).resizable().ignoresSafeArea())
    }
}

struct UexGradientBackground2Modifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Image(.background2Ic).resizable().ignoresSafeArea())
    }
}


extension View {
    func toastable() -> some View {
        modifier(ToastModifier())
    }
}
