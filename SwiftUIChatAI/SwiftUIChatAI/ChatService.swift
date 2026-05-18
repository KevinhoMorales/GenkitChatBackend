//
//  ChatService.swift
//  SwiftUIChatAI
//
//  Created by Kevinho Morales on 6/5/26.
//

import Foundation

enum ChatServiceError: LocalizedError {

    case badStatus(code: Int, body: String?)
    case serverMessage(String)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case let .badStatus(code, body):
            if let body, !body.isEmpty {
                return "Servidor (\(code)): \(body)"
            }
            return "El servidor respondió con código \(code)."
        case let .serverMessage(message):
            return message
        case .decodingFailed:
            return "No se pudo leer la respuesta del servidor."
        }
    }
}

class ChatService {

    static let shared = ChatService()

    private let baseURL =
    "https://us-central1-genkit-chat-ai-test.cloudfunctions.net/chat"

    func sendMessage(
        messages: [Message]
    ) async throws -> String {

        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.addValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let body = [
            "messages": messages
        ]

        request.httpBody =
        try JSONEncoder().encode(body)

        let (data, response) =
        try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw ChatServiceError.decodingFailed
        }

        let payload = try? JSONDecoder().decode(ChatResponse.self, from: data)

        if let payload {

            if payload.success, let text = payload.data {
                return text
            }

            let message = payload.error ?? payload.data ?? "Respuesta inválida del servidor."
            throw ChatServiceError.serverMessage(message)
        }

        let raw = String(data: data, encoding: .utf8)

        guard (200 ... 299).contains(http.statusCode) else {
            throw ChatServiceError.badStatus(code: http.statusCode, body: raw)
        }

        throw ChatServiceError.decodingFailed
    }
}
