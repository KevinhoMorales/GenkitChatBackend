//
//  ContentView.swift
//  SwiftUIChatAI
//
//  Created by Kevinho Morales on 6/5/26.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = ChatViewModel()
    @FocusState private var composerFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                ChatBackdrop()

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 18) {
                            if viewModel.messages.isEmpty {
                                ChatEmptyState()
                                    .padding(.top, 48)
                            }

                            ForEach(viewModel.messages) { message in
                                ChatMessageRow(message: message)
                                    .id(message.id)
                            }

                            if viewModel.isLoading {
                                ChatTypingRow()
                                    .id("typing")
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                        .padding(.top, 8)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: viewModel.messages.count) { _, _ in
                        scrollToEnd(proxy: proxy)
                    }
                    .onChange(of: viewModel.isLoading) { _, loading in
                        if loading {
                            scrollToEnd(proxy: proxy)
                        }
                    }
                }
            }
            .navigationTitle("DevLokos Chat AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .font(.body.weight(.semibold))
                        Text("DevLokos Chat")
                            .font(.headline.weight(.semibold))
                    }
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ChatComposer(
                    text: $viewModel.input,
                    isLoading: viewModel.isLoading,
                    isFocused: $composerFocused,
                    onSend: {
                        Task { await viewModel.send() }
                    }
                )
            }
        }
        .tint(Color(red: 0.35, green: 0.45, blue: 0.95))
    }

    private func scrollToEnd(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.28)) {
            if viewModel.isLoading {
                proxy.scrollTo("typing", anchor: .bottom)
            } else if let last = viewModel.messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

// MARK: - Backdrop

private struct ChatBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.95, blue: 1.0),
                    Color(red: 0.97, green: 0.97, blue: 0.99),
                    Color(red: 0.99, green: 0.98, blue: 0.96),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.blue.opacity(0.12),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 220
                    )
                )
                .frame(width: 420, height: 420)
                .offset(x: -120, y: -180)
                .allowsHitTesting(false)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.orange.opacity(0.1),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 200
                    )
                )
                .frame(width: 380, height: 380)
                .offset(x: 140, y: 280)
                .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Empty state

private struct ChatEmptyState: View {
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 88, height: 88)
                    .shadow(color: .black.opacity(0.06), radius: 16, y: 8)

                Image(systemName: "sparkles")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("¿En qué te ayudo?")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text("Escribe abajo y conversa con el asistente.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Message row

private struct ChatMessageRow: View {
    let message: Message

    private var isUser: Bool { message.role == "user" }
    private var isError: Bool { message.role == "error" }

    private var messageTextColor: Color {
        if isUser { return .white }
        if isError { return Color(red: 0.55, green: 0.22, blue: 0.18) }
        return Color.primary
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if isUser { Spacer(minLength: 48) }

            if !isUser {
                ChatAvatar(
                    systemName: isError ? "exclamationmark.triangle.fill" : "sparkles",
                    colors: isError
                        ? [.orange, .red]
                        : [.indigo, .blue, .cyan]
                )
            }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                if !isUser && !isError {
                    Text("Asistente")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                } else if isUser {
                    Text("Tú")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                } else if isError {
                    Text("No se pudo enviar")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                }

                Text(message.content)
                    .font(.body)
                    .foregroundStyle(messageTextColor)
                    .multilineTextAlignment(isUser ? .trailing : .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background {
                        if isError {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.orange.opacity(0.14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(Color.orange.opacity(0.35), lineWidth: 1)
                                )
                        } else if isUser {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.32, green: 0.48, blue: 1.0),
                                            Color(red: 0.45, green: 0.35, blue: 0.98),
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: Color.blue.opacity(0.25), radius: 12, y: 6)
                        } else {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                        }
                    }
            }

            if !isUser { Spacer(minLength: 36) }

            if isUser {
                ChatAvatar(
                    systemName: "person.fill",
                    colors: [.teal, .blue]
                )
            }
        }
    }
}

// MARK: - Avatar

private struct ChatAvatar: View {
    let systemName: String
    let colors: [Color]

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 34, height: 34)
                .shadow(color: colors.first?.opacity(0.35) ?? .clear, radius: 6, y: 3)

            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Typing

private struct ChatTypingRow: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ChatAvatar(
                systemName: "sparkles",
                colors: [.indigo, .blue, .cyan]
            )

            TimelineView(.animation(minimumInterval: 0.35)) { context in
                let step = Int(context.date.timeIntervalSinceReferenceDate / 0.35) % 3
                HStack(spacing: 5) {
                    ForEach(0 ..< 3, id: \.self) { index in
                        Circle()
                            .fill(Color.secondary.opacity(index == step ? 0.85 : 0.25))
                            .frame(width: 7, height: 7)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                )
            }

            Spacer(minLength: 36)
        }
    }
}

// MARK: - Composer

private struct ChatComposer: View {
    @Binding var text: String
    var isLoading: Bool
    var isFocused: FocusState<Bool>.Binding
    var onSend: () -> Void

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "text.bubble")
                    .font(.body)
                    .foregroundStyle(.tertiary)

                TextField("Escribe algo…", text: $text, axis: .vertical)
                    .focused(isFocused)
                    .lineLimit(1 ... 5)
                    .font(.body)
                    .submitLabel(.send)
                    .onSubmit {
                        if canSend { onSend() }
                    }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.04), radius: 12, y: 4)
            )

            Button(action: onSend) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 40))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(
                        canSend
                            ? Color.white
                            : Color.white.opacity(0.5),
                        canSend
                            ? Color.accentColor
                            : Color.gray.opacity(0.4)
                    )
            }
            .disabled(!canSend)
            .animation(.easeInOut(duration: 0.2), value: canSend)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .padding(.bottom, 4)
        .background(.bar)
    }
}

#Preview {
    ContentView()
}
