//
//  Message.swift
//  SwiftUIChatAI
//
//  Created by Kevinho Morales on 6/5/26.
//

import Foundation

struct Message: Identifiable, Codable {

    let id = UUID()
    let role: String
    let content: String
}
