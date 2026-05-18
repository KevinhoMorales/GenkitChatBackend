//
//  ChatViewModel.swift
//  SwiftUIChatAI
//
//  Created by Kevinho Morales on 6/5/26.
//

import Foundation
import Combine

@MainActor
class ChatViewModel: ObservableObject {

    @Published var input = ""

    @Published var messages: [Message] = []

    @Published var isLoading = false

    func send() async {

        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let userMessage = Message(
            role: "user",
            content: trimmed
        )

        messages.append(userMessage)

        let currentMessages = messages

        input = ""

        isLoading = true

        do {

            let response =
            try await ChatService.shared.sendMessage(
                messages: currentMessages
            )

            let aiMessage = Message(
                role: "assistant",
                content: response
            )

            messages.append(aiMessage)

        } catch {

            let text = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            let errorMessage = Message(
                role: "error",
                content: text
            )

            messages.append(errorMessage)
        }

        isLoading = false
    }
}
