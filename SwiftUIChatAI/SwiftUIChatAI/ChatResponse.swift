//
//  ChatResponse.swift
//  SwiftUIChatAI
//
//  Created by Kevinho Morales on 6/5/26.
//

import Foundation

struct ChatResponse: Codable {

    let success: Bool
    let data: String?
    let error: String?
}
