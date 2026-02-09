//
//  ToastView.swift
//  UEXiOS
//
//  Created by Maks Paidych on 02.02.2026.
//

import SwiftUI
import UIKit
import Combine

// MARK: - Toast Model

struct Toast: Identifiable, Equatable {
    let id = UUID()
    let type: ToastType
    let message: String
    let duration: Double
}

// MARK: - Toast Host Environment
private struct HasToastHostKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    fileprivate var hasToastHost: Bool {
        get { self[HasToastHostKey.self] }
        set { self[HasToastHostKey.self] = newValue }
    }
}


// MARK: - Toast View

struct ToastView: View {
    let toast: Toast
    let onClose: () -> Void
    
    @State private var progress: CGFloat = 1.0
    @State private var dragOffset: CGSize = .zero
    @State private var totalWidth: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(toast.type.color.opacity(0.2))
                        .frame(width: 28, height: 28)
                    
                    Image(toast.type.icon)
                        .foregroundColor(toast.type.color)
                        .font(.system(size: 14, weight: .bold))
                }
                
                Text(toast.message)
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(2)
                
                Spacer()
                
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.primaryGrayIcons)
                        .frame(width: 24, height: 24)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(7, corners: .allCorners)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            
            // Використання:
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(height: 10)
                
                Rectangle()
                    .fill(toast.type.style)
                    .frame(width: totalWidth * progress, height: 10)
            }
            .frame(height: 10)
            .mask(BottomRoundedRectangle(cornerRadius: 20))
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            totalWidth = geometry.size.width
                        }
                }
            )
            
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6).opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(toast.type.borderColor, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        )
        .offset(y: dragOffset.height)
        .gesture(
            DragGesture()
                .onChanged {
                    if $0.translation.height < 0 {
                        dragOffset = $0.translation
                    }
                }
                .onEnded {
                    if $0.translation.height < -40 {
                        withAnimation { onClose() }
                    } else {
                        withAnimation(.spring()) {
                            dragOffset = .zero
                        }
                    }
                }
        )
        .onAppear {
            withAnimation(.linear(duration: toast.duration)) {
                progress = 0.0
            }
        }
    }
}

struct BottomRoundedRectangle: Shape {
    let cornerRadius: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cornerRadius))
        path.addArc(
            center: CGPoint(x: rect.minX + cornerRadius, y: rect.maxY - cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(180),
            endAngle: .degrees(90),
            clockwise: true
        )
        path.addLine(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.maxX - cornerRadius, y: rect.maxY - cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(90),
            endAngle: .degrees(0),
            clockwise: true
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        return path
    }
}



// MARK: - Toast Modifier (Top Overlay)

struct ToastModifier: ViewModifier {
    @ObservedObject private var manager = ToastManager.shared
    @Environment(\.hasToastHost) private var hasToastHost
    
    func body(content: Content) -> some View {
        if hasToastHost {
            content
        } else {
            ZStack(alignment: .top) {
                content
                    .environment(\.hasToastHost, true)
                
                if let toast = manager.toast {
                    ToastView(toast: toast) {
                        withAnimation {
                            manager.toast = nil
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(999)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: manager.toast)
        }
    }
}



//MARK: #Preview
#Preview("Toast – All Types") {
    ZStack(alignment: .top) {
        Color.black
            .ignoresSafeArea()
        
        VStack(spacing: 12) {
            ToastView(
                toast: Toast(
                    type: .success,
                    message: "Saved successfully!",
                    duration: 3
                ),
                onClose: {}
            )
            
            ToastView(
                toast: Toast(
                    type: .warning,
                    message: "Something might be wrong.",
                    duration: 3
                ),
                onClose: {}
            )
            
            ToastView(
                toast: Toast(
                    type: .error,
                    message: "An error occurred!",
                    duration: 3
                ),
                onClose: {}
            )
            
            ToastView(
                toast: Toast(
                    type: .info,
                    message: "You are already logged in.",
                    duration: 3
                ),
                onClose: {}
            )
        }
        .padding(.top, 12)
        .padding(.horizontal, 16)
    }
}
