//
//  ContextMenuKitModifier..swift
//  ContextMenuKit
//
//  Created by dicky suryo on 02/10/25.
//

import SwiftUI
import UIKit

/// A lightweight, fully-custom SwiftUI context menu (not using `SwiftUI.Menu`).
/// Long-press to reveal; tap outside to dismiss.
public struct ContextMenuKitModifier<Preview: View>: ViewModifier {

    @State private var isPresented = false
    @State private var anchor: CGPoint = .zero
    @GestureState private var isPressing = false

    private let config: ContextMenuConfiguration<Preview>

    public init(config: ContextMenuConfiguration<Preview>) {
        self.config = config
    }

    public func body(content: Content) -> some View {
        content
            .background(GeometryReader { geo in
                Color.clear
                    .onChange(of: isPressing) { _ in
                        // noop
                    }
                    .onTapGesture {} // keep gesture arena happy
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.35)
                            .updating($isPressing) { value, state, _ in
                                state = value
                            }
                            .onEnded { _ in
                                anchor = CGPoint(x: geo.frame(in: .global).midX,
                                                 y: geo.frame(in: .global).midY)
                                if config.haptics { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                    isPresented = true
                                }
                            }
                    )
            })
            .overlay {
                if isPresented {
                    ContextMenuOverlay(
                        isPresented: $isPresented,
                        anchor: anchor,
                        actions: config.actions,
                        preview: config.preview?.content()
                    )
                    .transition(.opacity.animation(.easeInOut(duration: 0.15)))
                }
            }
    }
}

public extension View {
    /// Attach a ContextMenuKit to any SwiftUI view.
    func contextMenuKit<Preview: View>(
        actions: [ContextMenuAction],
        preview: (() -> Preview)? = nil,
        haptics: Bool = true
    ) -> some View {
        modifier(ContextMenuKitModifier(
            config: .init(
                actions: actions,
                preview: preview.map { ContextMenuPreview(content: $0) },
                haptics: haptics
            )
        ))
    }
}

private struct ContextMenuOverlay<Preview: View>: View {

    @Binding var isPresented: Bool
    var anchor: CGPoint
    var actions: [ContextMenuAction]
    var preview: Preview?

    @State private var scale: CGFloat = 0.96
    @State private var opacity: Double = 0

    var body: some View {
        ZStack {
            // Dim background
            Color.black.opacity(0.001) // capture taps
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.spring(response: 0.25)) { isPresented = false }
                }
                .background(
                    Color.black.opacity(0.25)
                        .ignoresSafeArea()
                        .onAppear {
                            withAnimation(.easeOut(duration: 0.12)) { opacity = 1 }
                        }
                        .opacity(opacity)
                )

            VStack(spacing: 10) {
                if let preview {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(uiColor: .systemBackground))
                        .overlay(
                            preview
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        )
                        .shadow(radius: 10, y: 6)
                        .frame(maxWidth: 260, maxHeight: 180)
                }

                VStack(spacing: 0) {
                    ForEach(actions) { action in
                        Button {
                            if action.isEnabled {
                                if action.role == .destructive {
                                    UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                                } else {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                                withAnimation(.spring(response: 0.22)) { isPresented = false }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                                    action.handler()
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                if let sys = action.systemImage {
                                    Image(systemName: sys)
                                        .imageScale(.medium)
                                        .frame(width: 18)
                                }
                                Text(action.title)
                                    .fontWeight(action.role == .destructive ? .semibold : .regular)
                                Spacer(minLength: 0)
                            }
                            .foregroundStyle(action.isEnabled
                                             ? (action.role == .destructive ? Color.red : Color.primary)
                                             : Color.secondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if action.id != actions.last?.id {
                            Divider()
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 12, y: 6)
                .frame(maxWidth: 300)
            }
            .scaleEffect(scale, anchor: .center)
            .onAppear {
                withAnimation(.spring(response: 0.22, dampingFraction: 0.9)) {
                    scale = 1.0
                }
            }
            .position(x: UIScreen.main.bounds.width/2, y: anchor.y)
            .padding()
        }
        .ignoresSafeArea()
    }
}
